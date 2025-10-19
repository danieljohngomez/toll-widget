package api

import (
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"testing"
)

type mockScraper struct {
	balance       float64
	alias         string
	err           error
	accountNumber string
}

func (m *mockScraper) GetBalance() (float64, string, error) {
	return m.balance, m.alias, m.err
}

func (m *mockScraper) GetAccountNumber() string {
	return m.accountNumber
}

func TestGetBalanceHandler_Success(t *testing.T) {
	mockScr := &mockScraper{balance: 1281.00, alias: "civic", err: nil, accountNumber: "1234567890"}
	handler := NewHandler(mockScr)

	req, err := http.NewRequest("GET", "/balance", nil)
	if err != nil {
		t.Fatal(err)
	}

	rr := httptest.NewRecorder()
	router := handler.SetupRoutes()
	router.ServeHTTP(rr, req)

	if status := rr.Code; status != http.StatusOK {
		t.Errorf("Expected status code %d, got %d", http.StatusOK, status)
	}

	var response BalanceResponse
	err = json.Unmarshal(rr.Body.Bytes(), &response)
	if err != nil {
		t.Fatalf("Failed to unmarshal response: %v", err)
	}

	if response.Balance != 1281.00 {
		t.Errorf("Expected balance 1281.00, got %f", response.Balance)
	}

	if response.AccountNumber != "1234567890" {
		t.Errorf("Expected account number 1234567890, got %s", response.AccountNumber)
	}

	if response.Alias != "civic" {
		t.Errorf("Expected alias 'civic', got %s", response.Alias)
	}
}

func TestGetBalanceHandler_Error(t *testing.T) {
	mockScr := &mockScraper{balance: 0, err: http.ErrNotSupported}
	handler := NewHandler(mockScr)

	req, err := http.NewRequest("GET", "/balance", nil)
	if err != nil {
		t.Fatal(err)
	}

	rr := httptest.NewRecorder()
	router := handler.SetupRoutes()
	router.ServeHTTP(rr, req)

	if status := rr.Code; status != http.StatusInternalServerError {
		t.Errorf("Expected status code %d, got %d", http.StatusInternalServerError, status)
	}

	var response map[string]interface{}
	err = json.Unmarshal(rr.Body.Bytes(), &response)
	if err != nil {
		t.Fatalf("Failed to unmarshal response: %v", err)
	}

	if _, ok := response["error"]; !ok {
		t.Error("Expected error field in response")
	}
}

func TestHealthHandler(t *testing.T) {
	mockScr := &mockScraper{}
	handler := NewHandler(mockScr)

	req, err := http.NewRequest("GET", "/health", nil)
	if err != nil {
		t.Fatal(err)
	}

	rr := httptest.NewRecorder()
	router := handler.SetupRoutes()
	router.ServeHTTP(rr, req)

	if status := rr.Code; status != http.StatusOK {
		t.Errorf("Expected status code %d, got %d", http.StatusOK, status)
	}

	var response map[string]string
	err = json.Unmarshal(rr.Body.Bytes(), &response)
	if err != nil {
		t.Fatalf("Failed to unmarshal response: %v", err)
	}

	if response["status"] != "ok" {
		t.Errorf("Expected status 'ok', got %s", response["status"])
	}
}
