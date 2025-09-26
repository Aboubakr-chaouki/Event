package main

import (
	"log"
	"os"

	"github.com/gofiber/fiber/v2"
	"github.com/joho/godotenv"
	"gorm.io/driver/mysql"
	"gorm.io/gorm"
	"server/controllers"
	"server/middleware"
	"server/models"
	"server/routes"
)

func main() {
	// Charger .env
	if err := godotenv.Load(); err != nil {
		log.Println("⚠️ Aucun fichier .env trouvé, utilisation des variables système")
	}

	dsn := os.Getenv("DB_USER") + ":" + os.Getenv("DB_PASSWORD") +
		"@tcp(" + os.Getenv("DB_HOST") + ":" + os.Getenv("DB_PORT") + ")/" +
		os.Getenv("DB_NAME") + "?charset=utf8mb4&parseTime=True&loc=Local"

	db, err := gorm.Open(mysql.Open(dsn), &gorm.Config{})
	if err != nil {
		log.Fatal("❌ Impossible de se connecter à la base de données:", err)
	}

	// Migration
	db.AutoMigrate(&models.User{}, &models.Sortie{}, &models.Message{}, &models.PointOfInterest{})

	// Init Fiber
	app := fiber.New()

	// Middleware CORS
	app.Use(middleware.CORS())

	// Inject DB dans les controllers & routes
	controllers.SetDB(db)      // 👈 pour Login, Users, Sorties, etc.
	routes.SetGoogleAuthDB(db) // 👈 pour Google OAuth

	// Routes
	routes.SetupUserRoutes(app, db)
	routes.SetupGoogleAuthRoutes(app)

	// Lancer serveur
	port := os.Getenv("PORT")
	if port == "" {
		port = "4242"
	}
	log.Println("🚀 Server running on port", port)
	app.Listen(":" + port)
}
