"""Optional local UI test. Install Playwright and its Chromium browser separately."""
import argparse
from pathlib import Path

from playwright.sync_api import sync_playwright

ROOT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--browser-path', default=None)
    parser.add_argument('--capture', action='store_true')
    args = parser.parse_args()
    with sync_playwright() as playwright:
        browser = playwright.chromium.launch(executable_path=args.browser_path, headless=True)
        for width in (1280, 390):
            page = browser.new_page(viewport={'width':width, 'height':1000})
            page.context.set_offline(True)
            errors = []
            page.on('pageerror',lambda err:errors.append(str(err)))
            page.goto((ROOT/'reports/index.html').as_uri())
            assert page.locator('#sources a').count()==7
            assert '50,680' in page.locator('#kpis').inner_text()
            if args.capture:
                if width==1280:
                    page.screenshot(path=ROOT/'reports/overview.png',full_page=True)
                else:
                    page.screenshot(path=ROOT/'mobile-check.png',full_page=True)
            for period in ['Q1','Q2','Q3','9M']:
                page.locator(f'button[data-p="{period}"]').click()
                assert page.locator('button[aria-pressed="true"]').get_attribute('data-p')==period
                assert page.locator('tr.active').count()==1
                for i in range(7):
                    page.select_option('#metric',index=i)
                    assert page.locator('#chart rect title').count()==11
                    assert page.locator('#bars .bar').count()==7
                    assert page.evaluate('document.documentElement.scrollWidth <= window.innerWidth')
                    assert all(x not in page.locator('body').inner_text()
                               for x in ['NaN','undefined','Infinity'])
            assert not errors, errors
            print(width, 'OK: 4 periods x 7 metrics')
            page.close()
        browser.close()


if __name__ == '__main__':
    main()
