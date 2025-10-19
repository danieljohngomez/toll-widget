package scraper

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"

	"github.com/chromedp/chromedp"
)

type Scraper struct {
	email         string
	password      string
	accountNumber string
	headless      bool
	allocCtx      context.Context
	ctx           context.Context
	cancel        context.CancelFunc
	allocCancel   context.CancelFunc
	ready         bool
	cachedAlias   string
}

type AliasCache struct {
	Aliases map[string]string `json:"aliases"`
}

const aliasCacheFile = "alias_cache.json"

func NewScraper(email, password, accountNumber string, headless bool) *Scraper {
	scraper := &Scraper{
		email:         email,
		password:      password,
		accountNumber: accountNumber,
		headless:      headless,
		ready:         false,
	}

	// Load cached alias for this account number
	scraper.cachedAlias = loadAliasFromCache(accountNumber)
	if scraper.cachedAlias != "" {
		fmt.Printf("[SCRAPER] Loaded cached alias for account %s: %s\n", accountNumber, scraper.cachedAlias)
	}

	return scraper
}

func loadAliasFromCache(accountNumber string) string {
	data, err := os.ReadFile(aliasCacheFile)
	if err != nil {
		// Cache file doesn't exist yet, that's okay
		return ""
	}

	var cache AliasCache
	if err := json.Unmarshal(data, &cache); err != nil {
		fmt.Printf("[SCRAPER] Warning: Failed to parse alias cache: %v\n", err)
		return ""
	}

	return cache.Aliases[accountNumber]
}

func saveAliasToCache(accountNumber, alias string) error {
	// Load existing cache
	var cache AliasCache
	data, err := os.ReadFile(aliasCacheFile)
	if err == nil {
		// File exists, load it
		if err := json.Unmarshal(data, &cache); err != nil {
			fmt.Printf("[SCRAPER] Warning: Failed to parse existing cache, creating new one: %v\n", err)
			cache = AliasCache{Aliases: make(map[string]string)}
		}
	} else {
		// File doesn't exist, create new cache
		cache = AliasCache{Aliases: make(map[string]string)}
	}

	// Update the alias
	cache.Aliases[accountNumber] = alias

	// Save to file
	data, err = json.MarshalIndent(cache, "", "  ")
	if err != nil {
		return fmt.Errorf("failed to marshal cache: %w", err)
	}

	if err := os.WriteFile(aliasCacheFile, data, 0644); err != nil {
		return fmt.Errorf("failed to write cache file: %w", err)
	}

	fmt.Printf("[SCRAPER] Saved alias to cache: %s -> %s\n", accountNumber, alias)
	return nil
}

func (s *Scraper) GetAccountNumber() string {
	return s.accountNumber
}

func (s *Scraper) Initialize() error {
	fmt.Println("[SCRAPER] Initializing browser and logging in...")

	opts := append(chromedp.DefaultExecAllocatorOptions[:],
		chromedp.Flag("headless", s.headless),
	)

	s.allocCtx, s.allocCancel = chromedp.NewExecAllocator(context.Background(), opts...)
	s.ctx, s.cancel = chromedp.NewContext(s.allocCtx)

	err := chromedp.Run(s.ctx,
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Println("[SCRAPER] Navigating to login page...")
			return nil
		}),
		chromedp.Navigate("https://autosweeprfidapps.com/customerportal/"),
		chromedp.WaitVisible(`input[name="email"]`, chromedp.ByQuery),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Println("[SCRAPER] Login page loaded, entering credentials...")
			return nil
		}),
		chromedp.SendKeys(`input[name="email"]`, s.email, chromedp.ByQuery),
		chromedp.SendKeys(`input[name="password"]`, s.password, chromedp.ByQuery),
		chromedp.Submit(`#btnlogin`, chromedp.ByQuery),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Println("[SCRAPER] Login form submitted, waiting for redirect...")
			return nil
		}),
		chromedp.WaitNotPresent(`#btnlogin`, chromedp.ByQuery),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Println("[SCRAPER] Login button gone, waiting for dashboard...")
			return nil
		}),
		chromedp.Sleep(2*time.Second),
		chromedp.WaitVisible(`tbody`, chromedp.ByQuery),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Println("[SCRAPER] Dashboard loaded! Browser ready for balance queries.")
			return nil
		}),
	)

	if err != nil {
		return fmt.Errorf("failed to initialize browser session: %w", err)
	}

	s.ready = true
	return nil
}

func (s *Scraper) Close() {
	if s.cancel != nil {
		s.cancel()
	}
	if s.allocCancel != nil {
		s.allocCancel()
	}
}

func (s *Scraper) GetBalance() (float64, string, error) {
	if !s.ready {
		return 0.0, "", errors.New("scraper not initialized, call Initialize() first")
	}

	var balanceText string
	var alias string
	var clickResult bool

	ctx, cancel := context.WithTimeout(s.ctx, 30*time.Second)
	defer cancel()

	// Only fetch alias if we don't have it cached
	needsAlias := s.cachedAlias == ""

	err := chromedp.Run(ctx,
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Printf("[SCRAPER] Searching for account %s...\n", s.accountNumber)
			return nil
		}),
		chromedp.Evaluate(fmt.Sprintf(`
			(function() {
				const rows = document.querySelectorAll('tbody tr');
				console.log('Found ' + rows.length + ' rows');
				for (let row of rows) {
					if (row.textContent.includes('%s')) {
						console.log('Found account row');

						%s

						const checkBalanceBtn = row.querySelector('button.btn-outline-success');
						if (checkBalanceBtn) {
							console.log('Clicking balance button');
							checkBalanceBtn.click();
							return true;
						}
					}
				}
				console.log('Account not found');
				return false;
			})()
		`, s.accountNumber, func() string {
			if needsAlias {
				return `
						// Extract alias from second column
						const cells = row.querySelectorAll('td');
						if (cells.length >= 2) {
							window.accountAlias = cells[1].textContent.trim();
							console.log('Extracted alias: ' + window.accountAlias);
						}`
			}
			return ""
		}()), &clickResult),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Printf("[SCRAPER] Check balance clicked: %v, waiting for popup...\n", clickResult)
			return nil
		}),
	)

	if err != nil {
		return 0.0, "", fmt.Errorf("failed to scrape balance: %w", err)
	}

	if !clickResult {
		return 0.0, "", fmt.Errorf("account %s not found in dashboard", s.accountNumber)
	}

	// Only fetch alias from page if we need it
	if needsAlias {
		err = chromedp.Run(ctx,
			chromedp.Evaluate(`window.accountAlias || ""`, &alias),
			chromedp.ActionFunc(func(ctx context.Context) error {
				fmt.Printf("[SCRAPER] Alias extracted: %s\n", alias)
				return nil
			}),
		)
		if err != nil {
			return 0.0, "", fmt.Errorf("failed to extract alias: %w", err)
		}

		// Cache the alias for future use
		if alias != "" {
			s.cachedAlias = alias
			if err := saveAliasToCache(s.accountNumber, alias); err != nil {
				fmt.Printf("[SCRAPER] Warning: Failed to save alias to cache: %v\n", err)
			}
		}
	} else {
		// Use cached alias
		alias = s.cachedAlias
		fmt.Printf("[SCRAPER] Using cached alias: %s\n", alias)
	}

	// Get the balance from the popup
	err = chromedp.Run(ctx,
		chromedp.Sleep(1*time.Second),
		chromedp.WaitVisible(`.swal2-title`, chromedp.ByQuery),
		chromedp.Text(`.swal2-title`, &balanceText, chromedp.ByQuery),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Printf("[SCRAPER] Balance text extracted: %s\n", balanceText)
			return nil
		}),
		chromedp.Click(`.swal2-confirm`, chromedp.ByQuery),
		chromedp.ActionFunc(func(ctx context.Context) error {
			fmt.Println("[SCRAPER] Closed popup, ready for next request")
			return nil
		}),
	)

	if err != nil {
		return 0.0, "", fmt.Errorf("failed to scrape balance: %w", err)
	}

	if balanceText == "" {
		return 0.0, "", errors.New("balance not found in popup")
	}

	balance, err := ParseBalance(balanceText)
	if err != nil {
		return 0.0, "", fmt.Errorf("failed to parse balance: %w", err)
	}

	return balance, alias, nil
}

func ParseBalance(text string) (float64, error) {
	cleaned := strings.ReplaceAll(text, ",", "")
	cleaned = strings.TrimSpace(cleaned)

	balance, err := strconv.ParseFloat(cleaned, 64)
	if err != nil {
		return 0.0, err
	}

	return balance, nil
}
