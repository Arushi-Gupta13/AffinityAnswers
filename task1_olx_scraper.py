#!/usr/bin/env python3
"""
OLX Car Cover Search Results Scraper
Scrapes search results from OLX for "Car Cover" and displays in table format
"""

import requests
from bs4 import BeautifulSoup
from tabulate import tabulate
import re


def scrape_olx_search(url):
    """
    Scrape OLX search results and extract title, description, and price
    
    Args:
        url: OLX search URL
        
    Returns:
        List of dictionaries containing ad information
    """
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
    }
    
    try:
        response = requests.get(url, headers=headers, timeout=10)
        response.raise_for_status()
        
        soup = BeautifulSoup(response.content, 'html.parser')
        results = []
        
        # Find all ad listings - OLX uses various class names for listings
        # Try multiple selectors to find ad items
        ad_selectors = [
            'div[data-aut-id="itemBox"]',
            'div._2tW1I',
            'div[class*="itemBox"]',
            'div[class*="listing"]',
            'div[data-aut-id*="item"]'
        ]
        
        ads = []
        for selector in ad_selectors:
            ads = soup.select(selector)
            if ads:
                break
        
        # If no ads found with selectors, try finding by data attributes
        if not ads:
            ads = soup.find_all('div', {'data-aut-id': re.compile(r'item')})
        
        # If still no ads, try finding by common OLX patterns
        if not ads:
            # Look for links that contain item IDs
            links = soup.find_all('a', href=re.compile(r'/item/'))
            for link in links:
                parent = link.find_parent('div')
                if parent:
                    ads.append(parent)
        
        print(f"Found {len(ads)} potential ad listings")
        
        for ad in ads:
            try:
                # Extract title
                title_elem = ad.find(['span', 'div', 'a'], {'data-aut-id': 'itemTitle'})
                if not title_elem:
                    title_elem = ad.find('span', class_=re.compile(r'title|heading', re.I))
                if not title_elem:
                    title_elem = ad.find('a', href=re.compile(r'/item/'))
                
                title = title_elem.get_text(strip=True) if title_elem else "N/A"
                
                # Extract description
                desc_elem = ad.find(['span', 'div'], {'data-aut-id': 'itemDescription'})
                if not desc_elem:
                    desc_elem = ad.find('span', class_=re.compile(r'description|detail', re.I))
                
                description = desc_elem.get_text(strip=True) if desc_elem else "N/A"
                
                # Extract price
                price_elem = ad.find(['span', 'div'], {'data-aut-id': 'itemPrice'})
                if not price_elem:
                    price_elem = ad.find('span', class_=re.compile(r'price', re.I))
                
                price = price_elem.get_text(strip=True) if price_elem else "N/A"
                
                # Only add if we have at least a title
                if title and title != "N/A":
                    results.append({
                        'Title': title[:80] + '...' if len(title) > 80 else title,
                        'Description': description[:100] + '...' if len(description) > 100 else description,
                        'Price': price
                    })
                    
            except Exception as e:
                print(f"Error processing ad: {e}")
                continue
        
        return results
        
    except requests.RequestException as e:
        print(f"Error fetching URL: {e}")
        return []
    except Exception as e:
        print(f"Error parsing content: {e}")
        return []


def main():
    """Main function to scrape and display results"""
    url = "https://www.olx.in/items/q-car-cover?isSearchCall=true"
    
    print("Scraping OLX for 'Car Cover' search results...")
    print(f"URL: {url}\n")
    
    results = scrape_olx_search(url)
    
    if results:
        # Display results in table format
        table_data = [[r['Title'], r['Description'], r['Price']] for r in results]
        headers = ['Title', 'Description', 'Price']
        
        print(f"\nFound {len(results)} results:\n")
        print(tabulate(table_data, headers=headers, tablefmt='grid', maxcolwidths=[50, 60, 20]))
    else:
        print("No results found. The page structure might have changed or requires JavaScript rendering.")
        print("\nNote: OLX may use JavaScript to load content dynamically.")
        print("Consider using Selenium or checking if the page requires authentication.")


if __name__ == "__main__":
    main()

