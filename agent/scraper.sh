#!/bin/bash

# Scraper Agent
# Fetches articles from Daily Maverick using curl and extracts titles/links using perl.

URL="https://www.dailymaverick.co.za/"
OUTPUT_DIR="/Users/chrisbarker/Repos/M2B/agent/output"
OUTPUT_FILE="$OUTPUT_DIR/articles.md"

mkdir -p "$OUTPUT_DIR"

echo "Scraping $URL..."

# Fetch and extract
# We look for a elements and the h3 title inside them.
curl -s -L "$URL" | perl -0777 -ne '
    while (/<a[^>]+href="([^"]+)"[^>]*>(?:(?!<\/a>).)*?<h3[^>]* title="([^"]+)"/sg) {
        $url = $1;
        $title = $2;
        # Clean up URL (relative to absolute)
        if ($url =~ /^\//) { $url = "https://www.dailymaverick.co.za" . $url; }
        # Deduplicate and basic cleaning
        $url =~ s/&amp;/&/g;
        if (!$seen{$url}++) {
            push @articles, [$title, $url];
        }
    }
    
    if (@articles) {
        print "# Daily Maverick Top Articles\n\n";
        print "Scraped on: " . localtime() . "\n\n";
        $i = 1;
        for $a (@articles) {
            print "$i. [$$a[0]]($$a[1])\n";
            $i++;
        }
    }
' > "$OUTPUT_FILE"

if [ -s "$OUTPUT_FILE" ]; then
    echo "Successfully scraped articles to $OUTPUT_FILE"
else
    echo "Error: No articles found or failed to write to $OUTPUT_FILE"
    exit 1
fi
