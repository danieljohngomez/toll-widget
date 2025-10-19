package api

import (
	"net/http"

	"github.com/gin-gonic/gin"
)

type BalanceScraper interface {
	GetBalance() (float64, string, error)
	GetAccountNumber() string
}

type Handler struct {
	scraper BalanceScraper
}

type BalanceResponse struct {
	Balance       float64 `json:"balance"`
	AccountNumber string  `json:"account_number"`
	Currency      string  `json:"currency"`
	Alias         string  `json:"alias"`
}

type ErrorResponse struct {
	Error string `json:"error"`
}

func NewHandler(scraper BalanceScraper) *Handler {
	return &Handler{
		scraper: scraper,
	}
}

func (h *Handler) SetupRoutes() *gin.Engine {
	gin.SetMode(gin.ReleaseMode)
	router := gin.Default()

	router.GET("/health", h.healthHandler)
	router.GET("/balance", h.getBalanceHandler)

	return router
}

func (h *Handler) healthHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"status": "ok",
	})
}

func (h *Handler) getBalanceHandler(c *gin.Context) {
	balance, alias, err := h.scraper.GetBalance()
	if err != nil {
		c.JSON(http.StatusInternalServerError, ErrorResponse{
			Error: err.Error(),
		})
		return
	}

	c.JSON(http.StatusOK, BalanceResponse{
		Balance:       balance,
		AccountNumber: h.scraper.GetAccountNumber(),
		Currency:      "PHP",
		Alias:         alias,
	})
}
