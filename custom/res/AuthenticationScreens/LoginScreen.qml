cat > custom/res/AuthenticationScreens/LoginScreen.qml << 'EOF'
// LoginScreen.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QGroundControl.Controls 1.0
import QGroundControl.ScreenTools 1.0
import QGroundControl.Palette 1.0
import "." as AuthScreens
import "AuthenticationManager.js" as AuthManager

Rectangle {
    id: loginScreen
    
    // Signals for navigation
    signal loginSuccessful(var user, string sessionToken)
    signal navigateToSignup()
    signal navigateToForgotPassword()
    
    // Properties
    property string errorMessage: ""
    property bool isLoading: false
    
    // Styling
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    // Beautiful gradient background
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#1e3c72" }
        GradientStop { position: 1.0; color: "#2a5298" }
    }
    
    // Main content
    Item {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth * 2
        
        // Logo and title
        Column {
            id: titleColumn
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.1
            spacing: ScreenTools.defaultFontPixelHeight
            
            Image {
                id: logoImage
                source: "/qgcimages/QGCLogoFull.png"
                height: ScreenTools.defaultFontPixelHeight * 4
                fillMode: Image.PreserveAspectFit
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            QGCLabel {
                text: qsTr("Welcome to QGroundControl")
                font.pointSize: ScreenTools.largeFontPointSize
                font.bold: true
                color: "white"
                anchors.horizontalCenter: parent.horizontalCenter
            }
            
            QGCLabel {
                text: qsTr("Please sign in to continue")
                font.pointSize: ScreenTools.defaultFontPointSize
                color: "#b0c4de"
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
        
        // Login form
        Rectangle {
            id: loginForm
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.8, ScreenTools.defaultFontPixelWidth * 40)
            height: formColumn.height + ScreenTools.defaultFontPixelHeight * 4
            color: "white"
            radius: ScreenTools.defaultFontPixelWidth * 0.5
            border.color: qgcPal.globalTheme === QGCPalette.Light ? "#e1e1e1" : "#404040"
            border.width: 1
            
            // Drop shadow effect
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 4
                anchors.leftMargin: 4
                color: "#40000000"
                radius: parent.radius
                z: parent.z - 1
            }
            
            Column {
                id: formColumn
                anchors.centerIn: parent
                width: parent.width - ScreenTools.defaultFontPixelWidth * 4
                spacing: ScreenTools.defaultFontPixelHeight * 0.75
                
                // Username field
                Column {
                    width: parent.width
                    spacing: ScreenTools.defaultFontPixelHeight * 0.25
                    
                    QGCLabel {
                        text: qsTr("Username or Email")
                        font.bold: true
                        color: qgcPal.text
                    }
                    
                    QGCTextField {
                        id: usernameField
                        width: parent.width
                        placeholderText: qsTr("Enter your username or email")
                        selectByMouse: true
                        onAccepted: passwordField.focus = true
                    }
                }
                
                // Password field
                Column {
                    width: parent.width
                    spacing: ScreenTools.defaultFontPixelHeight * 0.25
                    
                    QGCLabel {
                        text: qsTr("Password")
                        font.bold: true
                        color: qgcPal.text
                    }
                    
                    QGCTextField {
                        id: passwordField
                        width: parent.width
                        placeholderText: qsTr("Enter your password")
                        echoMode: TextInput.Password
                        selectByMouse: true
                        onAccepted: loginButton.clicked()
                    }
                }
                
                // Error message
                QGCLabel {
                    id: errorLabel
                    width: parent.width
                    text: errorMessage
                    color: qgcPal.colorRed
                    visible: errorMessage !== ""
                    wrapMode: Text.WordWrap
                }
                
                // Login button
                QGCButton {
                    id: loginButton
                    width: parent.width
                    text: isLoading ? qsTr("Signing In...") : qsTr("Sign In")
                    primary: true
                    enabled: !isLoading && usernameField.text.length > 0 && passwordField.text.length > 0
                    
                    onClicked: {
                        isLoading = true
                        errorMessage = ""
                        
                        // Perform login
                        var result = AuthManager.loginUser(usernameField.text.trim(), passwordField.text)
                        
                        if (result.success) {
                            loginScreen.loginSuccessful(result.user, result.sessionToken)
                        } else {
                            errorMessage = result.message
                        }
                        
                        isLoading = false
                    }
                }
                
                // Forgot password link
                QGCButton {
                    width: parent.width
                    text: qsTr("Forgot Password?")
                    flat: true
                    onClicked: loginScreen.navigateToForgotPassword()
                }
            }
        }
        
        // Signup link
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: ScreenTools.defaultFontPixelHeight * 2
            spacing: ScreenTools.defaultFontPixelWidth * 0.5
            
            QGCLabel {
                text: qsTr("Don't have an account?")
                color: "white"
                anchors.verticalCenter: parent.verticalCenter
            }
            
            QGCButton {
                text: qsTr("Sign Up")
                flat: true
                onClicked: loginScreen.navigateToSignup()
            }
        }
    }
}
EOF
