// SignupScreen.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QGroundControl.Controls 1.0
import QGroundControl.ScreenTools 1.0
import QGroundControl.Palette 1.0
import "AuthenticationManager.js" as AuthManager

Rectangle {
    id: signupScreen
    
    signal signupSuccessful()
    signal navigateToLogin()
    
    property string errorMessage: ""
    property string successMessage: ""
    property bool isLoading: false
    
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#667db6" }
        GradientStop { position: 1.0; color: "#0082c8" }
    }
    
    Item {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth * 2
        
        QGCButton {
            anchors.top: parent.top
            anchors.left: parent.left
            text: "← " + qsTr("Back")
            flat: true
            onClicked: signupScreen.navigateToLogin()
        }
        
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.8, ScreenTools.defaultFontPixelWidth * 40)
            height: formColumn.height + ScreenTools.defaultFontPixelHeight * 4
            color: "white"
            radius: ScreenTools.defaultFontPixelWidth * 0.5
            
            Column {
                id: formColumn
                anchors.centerIn: parent
                width: parent.width - ScreenTools.defaultFontPixelWidth * 4
                spacing: ScreenTools.defaultFontPixelHeight * 0.75
                
                QGCLabel {
                    text: qsTr("Create Account")
                    font.pointSize: ScreenTools.largeFontPointSize
                    font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                
                QGCTextField {
                    id: usernameField
                    width: parent.width
                    placeholderText: qsTr("Username (min 3 characters)")
                }
                
                QGCTextField {
                    id: emailField
                    width: parent.width
                    placeholderText: qsTr("Email address")
                }
                
                QGCTextField {
                    id: passwordField
                    width: parent.width
                    placeholderText: qsTr("Password (min 6 characters)")
                    echoMode: TextInput.Password
                }
                
                QGCTextField {
                    id: confirmPasswordField
                    width: parent.width
                    placeholderText: qsTr("Confirm password")
                    echoMode: TextInput.Password
                }
                
                QGCLabel {
                    width: parent.width
                    text: errorMessage
                    color: qgcPal.colorRed
                    visible: errorMessage !== ""
                    wrapMode: Text.WordWrap
                }
                
                QGCLabel {
                    width: parent.width
                    text: successMessage
                    color: qgcPal.colorGreen
                    visible: successMessage !== ""
                    wrapMode: Text.WordWrap
                }
                
                QGCButton {
                    width: parent.width
                    text: isLoading ? qsTr("Creating Account...") : qsTr("Create Account")
                    primary: true
                    enabled: !isLoading && usernameField.text.length >= 3 && 
                            emailField.text.length > 0 && passwordField.text.length >= 6 && 
                            passwordField.text === confirmPasswordField.text
                    
                    onClicked: {
                        isLoading = true
                        errorMessage = ""
                        
                        var result = AuthManager.registerUser(
                            usernameField.text.trim(),
                            emailField.text.trim(),
                            passwordField.text
                        )
                        
                        if (result.success) {
                            successMessage = "Account created! Redirecting to login..."
                            Qt.callLater(function() {
                                signupScreen.navigateToLogin()
                            })
                        } else {
                            errorMessage = result.message
                        }
                        
                        isLoading = false
                    }
                }
            }
        }
    }
}