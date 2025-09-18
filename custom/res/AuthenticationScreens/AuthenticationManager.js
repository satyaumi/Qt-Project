cat > custom/res/AuthenticationScreens/AuthenticationManager.js << 'EOF'
// AuthenticationManager.js - Handles user authentication and database operations
.pragma library
.import QtQuick.LocalStorage 2.0 as Sql

var _database;

// Initialize database
function getDatabase() {
    if (_database !== undefined) {
        return _database;
    }
    
    _database = Sql.LocalStorage.openDatabaseSync(
        "QGC_AuthDB", "1.0", "QGroundControl Authentication Database", 1000000
    );
    
    _database.transaction(function(tx) {
        // Create users table if it doesn't exist
        tx.executeSql('CREATE TABLE IF NOT EXISTS users (id INTEGER PRIMARY KEY AUTOINCREMENT, username TEXT UNIQUE NOT NULL, email TEXT UNIQUE NOT NULL, password TEXT NOT NULL, created_at DATETIME DEFAULT CURRENT_TIMESTAMP, last_login DATETIME)');
        
        // Create sessions table for session management
        tx.executeSql('CREATE TABLE IF NOT EXISTS sessions (id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER, session_token TEXT UNIQUE, created_at DATETIME DEFAULT CURRENT_TIMESTAMP, expires_at DATETIME, FOREIGN KEY(user_id) REFERENCES users(id))');
    });
    
    return _database;
}

// Hash password (simple implementation - in production use proper hashing)
function hashPassword(password) {
    // Simple hash function (replace with proper crypto in production)
    var hash = 0;
    for (var i = 0; i < password.length; i++) {
        var char = password.charCodeAt(i);
        hash = ((hash << 5) - hash) + char;
        hash = hash & hash; // Convert to 32-bit integer
    }
    return Math.abs(hash).toString();
}

// Generate session token
function generateSessionToken() {
    return Date.now().toString() + Math.random().toString(36).substr(2, 9);
}

// Register new user
function registerUser(username, email, password) {
    var db = getDatabase();
    var result = { success: false, message: "", userId: null };
    
    try {
        db.transaction(function(tx) {
            // Check if username already exists
            var checkUser = tx.executeSql('SELECT id FROM users WHERE username = ? OR email = ?', [username, email]);
            
            if (checkUser.rows.length > 0) {
                result.message = "Username or email already exists";
                return;
            }
            
            // Hash password and insert user
            var hashedPassword = hashPassword(password);
            var insertResult = tx.executeSql('INSERT INTO users (username, email, password) VALUES (?, ?, ?)', [username, email, hashedPassword]);
            
            if (insertResult.rowsAffected === 1) {
                result.success = true;
                result.userId = insertResult.insertId;
                result.message = "User registered successfully";
            } else {
                result.message = "Failed to register user";
            }
        });
    } catch (e) {
        result.message = "Database error: " + e.message;
    }
    
    return result;
}

// Login user
function loginUser(username, password) {
    var db = getDatabase();
    var result = { success: false, message: "", user: null, sessionToken: null };
    
    try {
        db.transaction(function(tx) {
            var hashedPassword = hashPassword(password);
            var userResult = tx.executeSql('SELECT id, username, email FROM users WHERE (username = ? OR email = ?) AND password = ?', [username, username, hashedPassword]);
            
            if (userResult.rows.length === 1) {
                var user = userResult.rows.item(0);
                
                // Update last login
                tx.executeSql('UPDATE users SET last_login = CURRENT_TIMESTAMP WHERE id = ?', [user.id]);
                
                // Create session
                var sessionToken = generateSessionToken();
                var expiresAt = new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString(); // 24 hours
                
                tx.executeSql('INSERT INTO sessions (user_id, session_token, expires_at) VALUES (?, ?, ?)', [user.id, sessionToken, expiresAt]);
                
                result.success = true;
                result.user = user;
                result.sessionToken = sessionToken;
                result.message = "Login successful";
            } else {
                result.message = "Invalid username or password";
            }
        });
    } catch (e) {
        result.message = "Database error: " + e.message;
    }
    
    return result;
}

// Validate session
function validateSession(sessionToken) {
    var db = getDatabase();
    var result = { valid: false, user: null };
    
    try {
        db.transaction(function(tx) {
            var sessionResult = tx.executeSql('SELECT s.user_id, u.username, u.email FROM sessions s JOIN users u ON s.user_id = u.id WHERE s.session_token = ? AND s.expires_at > CURRENT_TIMESTAMP', [sessionToken]);
            
            if (sessionResult.rows.length === 1) {
                result.valid = true;
                result.user = sessionResult.rows.item(0);
            }
        });
    } catch (e) {
        console.log("Session validation error:", e.message);
    }
    
    return result;
}

// Logout user
function logoutUser(sessionToken) {
    var db = getDatabase();
    
    try {
        db.transaction(function(tx) {
            tx.executeSql('DELETE FROM sessions WHERE session_token = ?', [sessionToken]);
        });
        return true;
    } catch (e) {
        console.log("Logout error:", e.message);
        return false;
    }
}

// Reset password (placeholder implementation)
function resetPassword(email) {
    // In a real implementation, this would send an email
    // For now, just return a mock success
    return {
        success: true,
        message: "Password reset instructions sent to your email"
    };
}
EOF
