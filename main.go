package main

import (
	"fmt"
	"log"

	"toll-widget/internal/api"
	"toll-widget/internal/config"
	"toll-widget/internal/scraper"
)

func main() {
	cfg, err := config.Load()
	if err != nil {
		log.Fatalf("Failed to load config: %v", err)
	}

	if cfg.AutosweepEmail == "" || cfg.AutosweepPassword == "" || cfg.AutosweepAccountNumber == "" {
		log.Fatal("Missing required environment variables. Please check .env file")
	}

	scr := scraper.NewScraper(
		cfg.AutosweepEmail,
		cfg.AutosweepPassword,
		cfg.AutosweepAccountNumber,
		cfg.Headless,
	)

	fmt.Println("Initializing browser session...")
	if err := scr.Initialize(); err != nil {
		log.Fatalf("Failed to initialize scraper: %v", err)
	}
	defer scr.Close()

	handler := api.NewHandler(scr)
	router := handler.SetupRoutes()

	addr := fmt.Sprintf(":%s", cfg.Port)
	fmt.Printf("\n✓ Browser initialized and logged in!\n")
	fmt.Printf("Starting toll widget API server on %s\n", addr)
	fmt.Printf("Endpoints:\n")
	fmt.Printf("  - GET /health  - Health check\n")
	fmt.Printf("  - GET /balance - Get RFID account balance\n\n")

	if err := router.Run(addr); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}
