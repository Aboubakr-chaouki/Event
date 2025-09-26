package routes

import (
	"encoding/json"
	"net/http"
	"net/url"
	"os"
	"strconv"

	"server/middleware"
	"server/models"

	"github.com/gofiber/fiber/v2"
	"gorm.io/gorm"
)

var db *gorm.DB

// On passe la DB au module Google OAuth
func SetGoogleAuthDB(database *gorm.DB) {
	db = database
}

func SetupGoogleAuthRoutes(app *fiber.App) {
	// 1️⃣ Redirection vers Google
	app.Get("/api/auth/google", func(c *fiber.Ctx) error {
		googleClientID := os.Getenv("GOOGLE_CLIENT_ID")
		redirectURI := os.Getenv("GOOGLE_REDIRECT_URL")

		if googleClientID == "" || redirectURI == "" {
			return c.Status(500).SendString("Google OAuth not configured")
		}

		u, _ := url.Parse("https://accounts.google.com/o/oauth2/v2/auth")
		q := u.Query()
		q.Set("client_id", googleClientID)
		q.Set("redirect_uri", redirectURI)
		q.Set("response_type", "code")
		q.Set("scope", "openid email profile")
		q.Set("access_type", "offline")
		q.Set("prompt", "consent")
		u.RawQuery = q.Encode()

		return c.Redirect(u.String(), fiber.StatusTemporaryRedirect)
	})

	// 2️⃣ Callback Google OAuth
	app.Get("/api/auth/google/callback", func(c *fiber.Ctx) error {
		code := c.Query("code")
		if code == "" {
			return c.Status(http.StatusBadRequest).JSON(fiber.Map{"error": "No code provided"})
		}

		// Échanger le code contre un token
		data := url.Values{}
		data.Set("code", code)
		data.Set("client_id", os.Getenv("GOOGLE_CLIENT_ID"))
		data.Set("client_secret", os.Getenv("GOOGLE_CLIENT_SECRET"))
		data.Set("redirect_uri", os.Getenv("GOOGLE_REDIRECT_URL"))
		data.Set("grant_type", "authorization_code")

		resp, err := http.PostForm("https://oauth2.googleapis.com/token", data)
		if err != nil {
			return c.Status(http.StatusInternalServerError).JSON(fiber.Map{"error": "Failed to get token"})
		}
		defer resp.Body.Close()

		var tokenResp map[string]interface{}
		if err := json.NewDecoder(resp.Body).Decode(&tokenResp); err != nil {
			return c.Status(http.StatusInternalServerError).JSON(fiber.Map{"error": "Invalid token response"})
		}

		// Récupérer infos utilisateur
		userInfoResp, err := http.Get("https://www.googleapis.com/oauth2/v3/userinfo?access_token=" + tokenResp["access_token"].(string))
		if err != nil {
			return c.Status(http.StatusInternalServerError).JSON(fiber.Map{"error": "Failed to fetch user info"})
		}
		defer userInfoResp.Body.Close()

		var userInfo map[string]interface{}
		if err := json.NewDecoder(userInfoResp.Body).Decode(&userInfo); err != nil {
			return c.Status(http.StatusInternalServerError).JSON(fiber.Map{"error": "Invalid user info"})
		}

		// Vérifier si l'utilisateur existe
		var user models.User
		email := userInfo["email"].(string)
		pseudo := userInfo["name"].(string)
		avatar := userInfo["picture"].(string)

		if err := db.Where("email = ?", email).First(&user).Error; err == gorm.ErrRecordNotFound {
			user = models.User{
				Email:  email,
				Pseudo: pseudo,
				Avatar: avatar,
			}
			if err := db.Create(&user).Error; err != nil {
				return c.Status(http.StatusInternalServerError).JSON(fiber.Map{"error": "Failed to create user"})
			}
		}

		// Générer ton JWT interne
		tokenString, err := middleware.GenerateToken(strconv.Itoa(int(user.ID)))
		if err != nil {
			return c.Status(http.StatusInternalServerError).JSON(fiber.Map{"error": "Impossible de générer le token"})
		}

		// Rediriger vers le frontend avec le token
		frontendURL := os.Getenv("FRONTEND_URL")
		redirect := frontendURL + "/authentification?token=" + tokenString
		return c.Redirect(redirect)
	})
}
