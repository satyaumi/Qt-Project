import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15

ApplicationWindow {
    id: mainWindow
    
    property bool isAuthenticated: false
    property string currentUser: ""
    property string currentScreen: "login" // "login", "signup", "forgot"
    property var userDatabase: ({}) // Simple in-memory user database
    
    visible: true
    width: 1200
    height: 800
    title: "QGroundControl - Authentication"
    
    // Initialize with demo users
    Component.onCompleted: {
        // Add some demo users
        userDatabase["admin"] = { password: "admin", email: "admin@qgc.com" }
        userDatabase["demo"] = { password: "demo", email: "demo@qgc.com" }
        console.log("✅ QGC Authentication System Loaded")
    }
    
    function authenticateUser(username, password) {
        if (userDatabase[username] && userDatabase[username].password === password) {
            isAuthenticated = true
            currentUser = username
            console.log("✅ Authentication successful for user:", currentUser)
            // Load original QGC after short delay
            loadOriginalQGC.start()
            return true
        }
        return false
    }
    
    function registerUser(username, email, password) {
        if (userDatabase[username]) {
            return { success: false, message: "Username already exists!" }
        }
        if (username.length < 3) {
            return { success: false, message: "Username must be at least 3 characters!" }
        }
        if (password.length < 4) {
            return { success: false, message: "Password must be at least 4 characters!" }
        }
        
        userDatabase[username] = { password: password, email: email }
        console.log("✅ User registered successfully:", username)
        return { success: true, message: "Account created successfully!" }
    }
    
    function logout() {
        isAuthenticated = false
        currentUser = ""
        currentScreen = "login"
        
        // Clear form fields
        if (loginForm.item) {
            loginForm.item.usernameField.text = ""
            loginForm.item.passwordField.text = ""
        }
        
        console.log("🔓 User logged out")
    }
    
    // Timer to load original QGC interface
    Timer {
        id: loadOriginalQGC
        interval: 1500 // 1.5 seconds delay to show success message
        onTriggered: {
            console.log("🗺️ Loading original QGroundControl interface...")
            // Here we would load the original QGC interface
            // For now, we'll show a placeholder that looks like QGC
        }
    }
    
    // Authentication Screens
    Rectangle {
        id: authContainer
        anchors.fill: parent
        visible: !isAuthenticated
        
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1e3c72" }
            GradientStop { position: 1.0; color: "#2a5298" }
        }
        
        // Dynamic content loader for different auth screens
        Loader {
            id: authLoader
            anchors.centerIn: parent
            sourceComponent: {
                switch(currentScreen) {
                    case "login": return loginComponent
                    case "signup": return signupComponent
                    case "forgot": return forgotPasswordComponent
                    default: return loginComponent
                }
            }
        }
    }
    
    // Login Component
    Component {
        id: loginComponent
        
        Column {
            spacing: 30
            
            // Logo and Title
            Column {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 15
                
                Text {
                    text: "🚁"
                    font.pointSize: 48
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                
                Text {
                    text: "QGroundControl"
                    color: "white"
                    font.pointSize: 32
                    font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                
                Text {
                    text: "Professional Drone Control Platform"
                    color: "#bdc3c7"
                    font.pointSize: 14
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
            
            // Login Form
            Rectangle {
                width: 420
                height: 400
                color: "white"
                radius: 15
                anchors.horizontalCenter: parent.horizontalCenter
                
                property alias usernameField: usernameInput
                property alias passwordField: passwordInput
                
                Column {
                    anchors.centerIn: parent
                    spacing: 25
                    width: 350
                    
                    Text {
                        text: "🔐 Sign In"
                        font.pointSize: 22
                        font.bold: true
                        color: "#2c3e50"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    
                    // Username Field
                    Column {
                        width: parent.width
                        spacing: 8
                        
                        Text {
                            text: "Username"
                            font.pointSize: 12
                            font.bold: true
                            color: "#34495e"
                        }
                        
                        TextField {
                            id: usernameInput
                            placeholderText: "Enter your username"
                            width: parent.width
                            height: 45
                            font.pointSize: 12
                            selectByMouse: true
                            
                            background: Rectangle {
                                color: "#f8f9fa"
                                border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                                border.width: 2
                                radius: 8
                            }
                        }
                    }
                    
                    // Password Field
                    Column {
                        width: parent.width
                        spacing: 8
                        
                        Text {
                            text: "Password"
                            font.pointSize: 12
                            font.bold: true
                            color: "#34495e"
                        }
                        
                        TextField {
                            id: passwordInput
                            placeholderText: "Enter your password"
                            echoMode: TextInput.Password
                            width: parent.width
                            height: 45
                            font.pointSize: 12
                            selectByMouse: true
                            onAccepted: loginBtn.clicked()
                            
                            background: Rectangle {
                                color: "#f8f9fa"
                                border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                                border.width: 2
                                radius: 8
                            }
                        }
                    }
                    
                    // Error Message
                    Text {
                        id: loginError
                        text: ""
                        color: "#e74c3c"
                        font.pointSize: 11
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: text.length > 0
                    }
                    
                    // Login Button
                    Button {
                        id: loginBtn
                        text: "🚀 Sign In to QGroundControl"
                        width: parent.width
                        height: 50
                        enabled: usernameInput.text.length > 0 && passwordInput.text.length > 0
                        font.pointSize: 13
                        font.bold: true
                        
                        onClicked: {
                            loginError.text = ""
                            if (authenticateUser(usernameInput.text, passwordInput.text)) {
                                // Success - authentication handled in function
                            } else {
                                loginError.text = "❌ Invalid username or password"
                            }
                        }
                        
                        background: Rectangle {
                            color: parent.enabled ? (parent.pressed ? "#2980b9" : "#3498db") : "#bdc3c7"
                            radius: 8
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            color: "white"
                            font.pointSize: parent.font.pointSize
                            font.bold: parent.font.bold
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                    
                    // Action Links
                    Column {
                        width: parent.width
                        spacing: 10
                        
                        Row {
                            anchors.horizontalCenter: parent.horizontalCenter
                            spacing: 10
                            
                            Text {
                                text: "Don't have an account?"
                                color: "#7f8c8d"
                                font.pointSize: 11
                                anchors.verticalCenter: parent.verticalCenter
                            }
                            
                            Text {
                                text: "Sign Up"
                                color: "#3498db"
                                font.pointSize: 11
                                font.underline: true
                                anchors.verticalCenter: parent.verticalCenter
                                
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: currentScreen = "signup"
                                }
                            }
                        }
                        
                        Text {
                            text: "Forgot Password?"
                            color: "#3498db"
                            font.pointSize: 11
                            font.underline: true
                            anchors.horizontalCenter: parent.horizontalCenter
                            
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: currentScreen = "forgot"
                            }
                        }
                        
                        Text {
                            text: "💡 Demo: admin/admin or demo/demo"
                            color: "#95a5a6"
                            font.pointSize: 10
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                    }
                }
            }
        }
    }
    
    // Signup Component
    Component {
        id: signupComponent
        
        Column {
            spacing: 25
            
            Text {
                text: "🚁 Create QGroundControl Account"
                color: "white"
                font.pointSize: 24
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            Rectangle {
                width: 420
                height: 500
                color: "white"
                radius: 15
                anchors.horizontalCenter: parent.horizontalCenter
                
                Column {
                    anchors.centerIn: parent
                    spacing: 20
                    width: 350
                    
                    Text {
                        text: "📝 Sign Up"
                        font.pointSize: 20
                        font.bold: true
                        color: "#2c3e50"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    
                    // Username Field
                    Column {
                        width: parent.width
                        spacing: 5
                        
                        Text {
                            text: "Username *"
                            font.pointSize: 11
                            font.bold: true
                            color: "#34495e"
                        }
                        
                        TextField {
                            id: signupUsername
                            placeholderText: "Choose a username (min 3 chars)"
                            width: parent.width
                            height: 40
                            font.pointSize: 11
                            
                            background: Rectangle {
                                color: "#f8f9fa"
                                border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                                border.width: 2
                                radius: 6
                            }
                        }
                    }
                    
                    // Email Field
                    Column {
                        width: parent.width
                        spacing: 5
                        
                        Text {
                            text: "Email Address *"
                            font.pointSize: 11
                            font.bold: true
                            color: "#34495e"
                        }
                        
                        TextField {
                            id: signupEmail
                            placeholderText: "Enter your email address"
                            width: parent.width
                            height: 40
                            font.pointSize: 11
                            
                            background: Rectangle {
                                color: "#f8f9fa"
                                border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                                border.width: 2
                                radius: 6
                            }
                        }
                    }
                    
                    // Password Field
                    Column {
                        width: parent.width
                        spacing: 5
                        
                        Text {
                            text: "Password *"
                            font.pointSize: 11
                            font.bold: true
                            color: "#34495e"
                        }
                        
                        TextField {
                            id: signupPassword
                            placeholderText: "Create a password (min 4 chars)"
                            echoMode: TextInput.Password
                            width: parent.width
                            height: 40
                            font.pointSize: 11
                            
                            background: Rectangle {
                                color: "#f8f9fa"
                                border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                                border.width: 2
                                radius: 6
                            }
                        }
                    }
                    
                    // Confirm Password Field
                    Column {
                        width: parent.width
                        spacing: 5
                        
                        Text {
                            text: "Confirm Password *"
                            font.pointSize: 11
                            font.bold: true
                            color: "#34495e"
                        }
                        
                        TextField {
                            id: confirmPassword
                            placeholderText: "Confirm your password"
                            echoMode: TextInput.Password
                            width: parent.width
                            height: 40
                            font.pointSize: 11
                            
                            background: Rectangle {
                                color: "#f8f9fa"
                                border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                                border.width: 2
                                radius: 6
                            }
                        }
                    }
                    
                    // Messages
                    Text {
                        id: signupError
                        text: ""
                        color: "#e74c3c"
                        font.pointSize: 10
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: text.length > 0
                        wrapMode: Text.WordWrap
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                    }
                    
                    Text {
                        id: signupSuccess
                        text: ""
                        color: "#27ae60"
                        font.pointSize: 10
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: text.length > 0
                        wrapMode: Text.WordWrap
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                    }
                    
                    // Create Account Button
                    Button {
                        text: "✨ Create Account"
                        width: parent.width
                        height: 45
                        enabled: signupUsername.text.length >= 3 && 
                                signupEmail.text.length > 0 && 
                                signupPassword.text.length >= 4 &&
                                signupPassword.text === confirmPassword.text
                        
                        onClicked: {
                            signupError.text = ""
                            signupSuccess.text = ""
                            
                            var result = registerUser(signupUsername.text, signupEmail.text, signupPassword.text)
                            
                            if (result.success) {
                                signupSuccess.text = "✅ " + result.message + " You can now sign in!"
                                // Clear form
                                signupUsername.text = ""
                                signupEmail.text = ""
                                signupPassword.text = ""
                                confirmPassword.text = ""
                                
                                // Auto redirect to login after 2 seconds
                                signupRedirect.start()
                            } else {
                                signupError.text = "❌ " + result.message
                            }
                        }
                        
                        background: Rectangle {
                            color: parent.enabled ? (parent.pressed ? "#2980b9" : "#3498db") : "#bdc3c7"
                            radius: 6
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            color: "white"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                    
                    // Back to Login
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 5
                        
                        Text {
                            text: "Already have an account?"
                            color: "#7f8c8d"
                            font.pointSize: 10
                        }
                        
                        Text {
                            text: "Sign In"
                            color: "#3498db"
                            font.pointSize: 10
                            font.underline: true
                            
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: currentScreen = "login"
                            }
                        }
                    }
                }
            }
        }
    }
    
    // Forgot Password Component
    Component {
        id: forgotPasswordComponent
        
        Column {
            spacing: 25
            
            Text {
                text: "🔑 Reset Password"
                color: "white"
                font.pointSize: 24
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            Rectangle {
                width: 420
                height: 300
                color: "white"
                radius: 15
                anchors.horizontalCenter: parent.horizontalCenter
                
                Column {
                    anchors.centerIn: parent
                    spacing: 20
                    width: 350
                    
                    Text {
                        text: "📧 Enter your email address"
                        font.pointSize: 16
                        color: "#2c3e50"
                        anchors.horizontalCenter: parent.horizontalCenter
                    }
                    
                    TextField {
                        id: forgotEmail
                        placeholderText: "Enter your email address"
                        width: parent.width
                        height: 45
                        
                        background: Rectangle {
                            color: "#f8f9fa"
                            border.color: parent.activeFocus ? "#3498db" : "#dee2e6"
                            border.width: 2
                            radius: 6
                        }
                    }
                    
                    Button {
                        text: "📨 Send Reset Instructions"
                        width: parent.width
                        height: 45
                        enabled: forgotEmail.text.length > 0
                        
                        onClicked: {
                            console.log("Password reset requested for:", forgotEmail.text)
                            forgotSuccess.visible = true
                            forgotRedirect.start()
                        }
                        
                        background: Rectangle {
                            color: parent.enabled ? "#27ae60" : "#bdc3c7"
                            radius: 6
                        }
                        
                        contentItem: Text {
                            text: parent.text
                            color: "white"
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                    
                    Text {
                        id: forgotSuccess
                        text: "✅ Password reset instructions sent to your email!"
                        color: "#27ae60"
                        font.pointSize: 11
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: false
                    }
                    
                    Text {
                        text: "← Back to Sign In"
                        color: "#3498db"
                        font.pointSize: 12
                        font.underline: true
                        anchors.horizontalCenter: parent.horizontalCenter
                        
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: currentScreen = "login"
                        }
                    }
                }
            }
        }
    }
    
    // Timers
    Timer {
        id: signupRedirect
        interval: 2000
        onTriggered: currentScreen = "login"
    }
    
    Timer {
        id: forgotRedirect
        interval: 3000
        onTriggered: currentScreen = "login"
    }
    
    // Main QGC Interface (Original Map View)
    Rectangle {
        id: qgcMainInterface
        anchors.fill: parent
        visible: isAuthenticated
        color: "#2c3e50"
        
        // Header with user info and logout
        Rectangle {
            id: mainHeader
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 60
            color: "#34495e"
            
            Row {
                anchors.left: parent.left
                anchors.leftMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                spacing: 15
                
                Text {
                    text: "🚁"
                    font.pointSize: 20
                    color: "white"
                    anchors.verticalCenter: parent.verticalCenter
                }
                
                Text {
                    text: "QGroundControl"
                    color: "white"
                    font.pointSize: 16
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                }
                
                Rectangle {
                    width: 2
                    height: 30
                    color: "#7f8c8d"
                    anchors.verticalCenter: parent.verticalCenter
                }
                
                Text {
                    text: "Welcome, " + currentUser
                    color: "#ecf0f1"
                    font.pointSize: 12
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            
            Button {
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                text: "🚪 Logout"
                height: 35
                onClicked: logout()
                
                background: Rectangle {
                    color: parent.pressed ? "#c0392b" : "#e74c3c"
                    radius: 6
                }
                
                contentItem: Text {
                    text: parent.text
                    color: "white"
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
        
        // QGC-style interface placeholder
        Rectangle {
            anchors.top: mainHeader.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            color: "#34495e"
            
            // This is where we'll integrate the original QGC map interface
            Text {
                anchors.centerIn: parent
                text: "🗺️ Original QGroundControl Map Interface\nWould Be Loaded Here\n\n(Flight Display, Mission Planning, Vehicle Setup, etc.)\n\n🔧 Integration with original QGC components needed"
                color: "white"
                font.pointSize: 18
                horizontalAlignment: Text.AlignHCenter
                lineHeight: 1.5
            }
            
            // Demo buttons showing where original QGC features would go
            Row {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottomMargin: 50
                spacing: 20
                
                Button {
                    text: "🗺️ Flight Display"
                    enabled: false
                    background: Rectangle { color: "#7f8c8d"; radius: 5 }
                }
                
                Button {
                    text: "📍 Plan"
                    enabled: false
                    background: Rectangle { color: "#7f8c8d"; radius: 5 }
                }
                
                Button {
                    text: "⚙️ Setup"
                    enabled: false
                    background: Rectangle { color: "#7f8c8d"; radius: 5 }
                }
                
                Button {
                    text: "📊 Analyze"
                    enabled: false
                    background: Rectangle { color: "#7f8c8d"; radius: 5 }
                }
            }
        }
    }
    
    // Store login form reference for logout clearing
    property alias loginForm: authLoader
}