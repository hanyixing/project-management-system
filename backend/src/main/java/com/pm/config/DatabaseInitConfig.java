package com.pm.config;

import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.Statement;

@Component
public class DatabaseInitConfig implements CommandLineRunner {

    @Override
    public void run(String... args) throws Exception {
        String dbPath = "database/pm.db";
        String sqlFilePath = "src/main/resources/data.sql";
        
        // Check if database needs initialization
        if (needsInitialization(dbPath)) {
            System.out.println("Database not found or empty, initializing...");
            initializeDatabase(dbPath, sqlFilePath);
        } else {
            System.out.println("Database already exists, skipping initialization.");
        }
    }
    
    private boolean needsInitialization(String dbPath) {
        try {
            Path dbFile = Paths.get(dbPath);
            
            // If database file doesn't exist, needs initialization
            if (!Files.exists(dbFile)) {
                return true;
            }
            
            // Check if database has tables (not empty)
            Connection conn = DriverManager.getConnection("jdbc:sqlite:" + dbPath);
            Statement stmt = conn.createStatement();
            
            // Check if users table exists and has data
             try {
                 java.sql.ResultSet rs = stmt.executeQuery("SELECT COUNT(*) FROM users");
                 if (rs.next() && rs.getInt(1) > 0) {
                    stmt.close();
                    conn.close();
                    return false; // Database has data, no need to initialize
                }
            } catch (Exception e) {
                // Table doesn't exist, needs initialization
                stmt.close();
                conn.close();
                return true;
            }
            
            stmt.close();
            conn.close();
            return true; // Database exists but empty
            
        } catch (Exception e) {
            System.err.println("Error checking database: " + e.getMessage());
            return true; // If error, assume needs initialization
        }
    }
    
    private void initializeDatabase(String dbPath, String sqlFilePath) {
        try {
            // Read SQL file content
            String sqlContent = new String(Files.readAllBytes(Paths.get(sqlFilePath)));
            
            // Connect to SQLite database
            Connection conn = DriverManager.getConnection("jdbc:sqlite:" + dbPath);
            Statement stmt = conn.createStatement();
            
            // Remove comments and split SQL statements properly
            String[] lines = sqlContent.split("\n");
            StringBuilder currentStatement = new StringBuilder();
            
            for (String line : lines) {
                line = line.trim();
                // Skip empty lines and comments
                if (line.isEmpty() || line.startsWith("--") || line.startsWith("SELECT 'Database")) {
                    continue;
                }
                
                currentStatement.append(line).append(" ");
                
                // If line ends with semicolon, execute the statement
                if (line.endsWith(";")) {
                    String sql = currentStatement.toString().trim();
                    if (!sql.isEmpty()) {
                        try {
                            stmt.execute(sql);
                            System.out.println("Executed: " + sql.substring(0, Math.min(80, sql.length())) + "...");
                        } catch (Exception e) {
                            System.err.println("Error executing: " + sql.substring(0, Math.min(80, sql.length())));
                            System.err.println("Error: " + e.getMessage());
                        }
                    }
                    currentStatement = new StringBuilder();
                }
            }
            
            stmt.close();
            conn.close();
            
            System.out.println("Database initialization completed successfully!");
            
        } catch (IOException e) {
            System.err.println("Error reading SQL file: " + e.getMessage());
        } catch (Exception e) {
            System.err.println("Database error: " + e.getMessage());
        }
    }
}