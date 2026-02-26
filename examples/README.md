# Chrome noVNC Docker Examples

This directory contains example scripts and configurations.

## Playwright Example

```python
from playwright.sync_api import sync_playwright

# Connect to remote Chrome instance
BROWSER_WS_ENDPOINT = "ws://localhost:9222/devtools/browser/your-browser-id"

def main():
    with sync_playwright() as p:
        # Connect to existing Chrome via CDP
        browser = p.chromium.connect_over_cdp("http://localhost:9222")
        
        # Create new context and page
        context = browser.new_context(viewport={"width": 1920, "height": 1080})
        page = context.new_page()
        
        # Navigate and interact
        page.goto("https://example.com")
        print(f"Title: {page.title()}")
        
        # Take screenshot
        page.screenshot(path="example.png", full_page=True)
        
        # Cleanup
        context.close()
        browser.close()

if __name__ == "__main__":
    main()
```

## Selenium Example

```python
from selenium import webdriver
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait
from selenium.webdriver.support import expected_conditions as EC

# Configure Chrome options
chrome_options = Options()
chrome_options.add_experimental_option("debuggerAddress", "localhost:9222")

# Connect to remote Chrome
driver = webdriver.Chrome(options=chrome_options)

# Navigate
driver.get("https://example.com")
print(f"Title: {driver.title}")

# Find element
element = WebDriverWait(driver, 10).until(
    EC.presence_of_element_located((By.TAG_NAME, "h1"))
)
print(f"H1: {element.text}")

# Cleanup
driver.quit()
```

## Puppeteer Example

```javascript
const puppeteer = require('puppeteer');

(async () => {
    // Connect to existing Chrome
    const browser = await puppeteer.connect({
        browserWSEndpoint: 'ws://localhost:9222/devtools/browser/your-browser-id'
    });
    
    const page = await browser.newPage();
    await page.setViewport({ width: 1920, height: 1080 });
    
    await page.goto('https://example.com');
    console.log('Title:', await page.title());
    
    await page.screenshot({ path: 'example.png', fullPage: true });
    
    await browser.close();
})();
```

## Docker Compose with Custom Network

```yaml
version: '3.8'

services:
  chrome-novnc:
    build: .
    ports:
      - "8080:8080"
      - "9222:9222"
    networks:
      - automation-net
    environment:
      - SCREEN_WIDTH=2560
      - SCREEN_HEIGHT=1440

  # Your automation script
  scraper:
    image: python:3.11-slim
    volumes:
      - ./scraper:/app
    working_dir: /app
    command: python scraper.py
    depends_on:
      - chrome-novnc
    networks:
      - automation-net

networks:
  automation-net:
    driver: bridge
```
