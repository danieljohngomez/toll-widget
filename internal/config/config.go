package config

import (
	"os"
	"strconv"

	"github.com/joho/godotenv"
)

type Config struct {
	AutosweepEmail         string
	AutosweepPassword      string
	AutosweepAccountNumber string
	Headless               bool
	Port                   string
}

func Load() (*Config, error) {
	// Load .env file if it exists
	_ = godotenv.Load()

	headless, _ := strconv.ParseBool(os.Getenv("HEADLESS"))

	return &Config{
		AutosweepEmail:         os.Getenv("AUTOSWEEP_EMAIL"),
		AutosweepPassword:      os.Getenv("AUTOSWEEP_PASSWORD"),
		AutosweepAccountNumber: os.Getenv("AUTOSWEEP_ACCOUNT_NUMBER"),
		Headless:               headless,
		Port:                   getEnvOrDefault("PORT", "8080"),
	}, nil
}

func getEnvOrDefault(key, defaultValue string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return defaultValue
}
