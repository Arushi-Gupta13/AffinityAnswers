# GitHub Setup Instructions

## Initializing Git Repository

If git is not already initialized, run:

```bash
cd /Users/arushigarg/Downloads/AffinityAnswers
git init
git add .
git commit -m "Initial commit: AffinityAnswers coding assessment solutions"
```

## Pushing to GitHub

1. Create a new repository on GitHub (https://github.com/new)
2. Name it something like `AffinityAnswers` or `affinity-answers-solutions`
3. Do NOT initialize with README, .gitignore, or license (we already have these)
4. After creating the repository, run:

```bash
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git
git branch -M main
git push -u origin main
```

Replace `YOUR_USERNAME` and `YOUR_REPO_NAME` with your actual GitHub username and repository name.

## Repository Contents

- `task1_olx_scraper.py` - OLX scraper for car cover search results
- `task2_rfam_queries.sql` - SQL queries for Rfam database questions
- `task3_amfi_extract.sh` - Shell script for AMFI data extraction
- `requirements.txt` - Python dependencies
- `README.md` - Project documentation
- `.gitignore` - Git ignore file

