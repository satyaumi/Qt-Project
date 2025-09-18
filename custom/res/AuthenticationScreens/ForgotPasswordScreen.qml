// ForgotPasswordScreen.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QGroundControl.Controls 1.0
import QGroundControl.ScreenTools 1.0
import QGroundControl.Palette 1.0
import "AuthenticationManager.js" as AuthManager

Rectangle {
    id: forgotPasswordScreen
    
    signal navigateToLogin()
    
    property string message: ""
    property bool isLoading: false
    
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#a8edea" }
        GradientStop { position: 1.0; color: "#fed6e3" }
    }
    
    Item {
        anchors.fill: parent
        anchors.margins: ScreenTools.defaultFontPixelWidth * 2
        
        QGCButton {
            anchors.top: parent.top
            anchors.left: parent.left
            text: "← " + qsTr("Back")
            flat: true
            onClicked: forgotPasswordScreen.navigateToLogin()
        }
        
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.8, ScreenTools.defaultFontPixelWidth * 35)
            height: resetColumn.height + ScreenTools.defaultFontPixelHeight * 3
            color: "white"
            radius: ScreenTools.defaultFontPixelWidth * 0.5
            
            Column {
                id: resetColumn
                anchors.centerIn: parent
                width: parent.width - ScreenTools.defaultFontPixelWidth * 3
                spacing: ScreenTools.defaultFontPixelHeight
                
                QGCLabel {
                    text: qsTr("Reset Password")
                    font.pointSize: ScreenTools.largeFontPointSize
                    font.bold: true
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                
                QGCTextField {
                    id: emailField
                    width: parent.width
                    placeholderText: qsTr("Enter your email address")
                }
                
                QGCLabel {
                    width: parent.width
                    text: message
                    color: message.includes("sent") ? qgcPal.colorGreen : qgcPal.colorRed
                    visible: message !== ""
                    wrapMode: Text.WordWrap
                }
                
                QGCButton {
                    width: parent.width
                    text: isLoading ? qsTr("Sending...") : qsTr("Send Reset Instructions")
                    primary: true
                    enabled: !isLoading && emailField.text.length > 0
                    
                    onClicked: {
                        isLoading = true
                        var result = AuthManager.resetPassword(emailField.text.trim())
                        message = result.message
                        isLoading = false
                    }
                }
            }
        }
    }
}