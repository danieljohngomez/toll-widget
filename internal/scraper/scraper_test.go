package scraper

import (
	"testing"
)

func TestNewScraper(t *testing.T) {
	scraper := NewScraper("test@example.com", "password123", "1234567890", true)

	if scraper == nil {
		t.Fatal("Expected scraper to be created, got nil")
	}

	if scraper.email != "test@example.com" {
		t.Errorf("Expected email to be test@example.com, got %s", scraper.email)
	}

	if scraper.password != "password123" {
		t.Errorf("Expected password to be password123, got %s", scraper.password)
	}

	if scraper.accountNumber != "1234567890" {
		t.Errorf("Expected account number to be 1234567890, got %s", scraper.accountNumber)
	}
}

func TestGetBalance_NotInitialized(t *testing.T) {
	scraper := NewScraper("test@example.com", "password", "1234567890", true)

	balance, alias, err := scraper.GetBalance()

	if err == nil {
		t.Error("Expected error for uninitialized scraper, got nil")
	}

	if err.Error() != "scraper not initialized, call Initialize() first" {
		t.Errorf("Expected specific error message, got: %s", err.Error())
	}

	if balance != 0.0 {
		t.Errorf("Expected balance to be 0.0, got %f", balance)
	}

	if alias != "" {
		t.Errorf("Expected alias to be empty, got %s", alias)
	}
}

func TestParseBalance(t *testing.T) {
	tests := []struct {
		name     string
		input    string
		expected float64
		wantErr  bool
	}{
		{
			name:     "balance with comma",
			input:    "1,281.00",
			expected: 1281.00,
			wantErr:  false,
		},
		{
			name:     "balance without comma",
			input:    "500.50",
			expected: 500.50,
			wantErr:  false,
		},
		{
			name:     "balance with spaces",
			input:    "  750.25  ",
			expected: 750.25,
			wantErr:  false,
		},
		{
			name:     "invalid balance",
			input:    "invalid",
			expected: 0.0,
			wantErr:  true,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			result, err := ParseBalance(tt.input)

			if tt.wantErr {
				if err == nil {
					t.Errorf("Expected error, got nil")
				}
			} else {
				if err != nil {
					t.Errorf("Unexpected error: %v", err)
				}
				if result != tt.expected {
					t.Errorf("Expected %f, got %f", tt.expected, result)
				}
			}
		})
	}
}
