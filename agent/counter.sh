#!/bin/bash

# Counter Agent
# Counts the number of articles in the scraper output file.

INPUT_FILE="/Users/chrisbarker/Repos/M2B/agent/output/articles.md"

if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: $INPUT_FILE not found. Run scraper.sh first."
    exit 1
fi

# Count lines that look like markdown list items with links
COUNT=$(grep -cE '^[0-9]+\. \[' "$INPUT_FILE")

echo "Total articles found in $INPUT_FILE: $COUNT"
