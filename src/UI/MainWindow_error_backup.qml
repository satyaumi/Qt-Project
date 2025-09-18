// CustomMainWindow.qml - QGroundControl with Authentication
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Window 2.15
import QtQuick.Dialogs 1.3

import QGroundControl 1.0
import QGroundControl.Controls 1.0
import QGroundControl.ScreenTools 1.0
import QGroundControl.FlightDisplay 1.0
import QGroundControl.FlightMap 1.0
import QGroundControl.Palette 1.0

// Import our authentication screens
import "AuthenticationScreens" as Auth
import "AuthenticationScreens/AuthenticationManager.js" as AuthManager

ApplicationWindow {
    id: mainWindow
    
    // Authentication state management
    property bool isAuthenticated: false
    property var currentUser: null
    property string sessionToken: ""
    property bool authenticationChecked: false
    
    // Original QGC properties
    visible: true
    minimumWidth: ScreenTools.isMobile ? Screen.width : Math.min(ScreenTools.defaultFontPixelWidth * 100, Screen.width)
    minimumHeight: ScreenTools.isMobile ? Screen.height : Math.min(ScreenTools.defaultFontPixelWidth * 50, Screen.height)
    
    // QGC styling
    QGCPalette { id: qgcPal; colorGroupEnabled: true }
    
    Component.onCompleted: {
        // Check for existing session on startup
        checkExistingSession()
        
        // Original QGC window sizing logic
        if (!ScreenTools.isMobile) {
            if (Screen.height / ScreenTools.realPixelDensity < 120) {
                showMaximized()
            } else {
                width = ScreenTools.isMobile ? Screen.width : Math.min(250 * Screen.pixelDensity, Screen.width)
                height = ScreenTools.isMobile ? Screen.height : Math.min(150 * Screen.pixelDensity, Screen.height)
            }
        }
        
        authenticationChecked = true
    }
    
    function checkExistingSession() {
        // Check if there's a stored session token (you can enhance this with QGC settings)
        // For now, we'll require authentication each time
        isAuthenticated = false
        console.log("Checking existing session - requiring fresh authentication")
    }
    
    function logout() {
        if (sessionToken !== "") {
            AuthManager.logoutUser(sessionToken)
        }
        isAuthenticated = false
        currentUser = null
        sessionToken = ""
        console.log("User logged out successfully")
    }
    
    // Main content switcher
    Loader {
        id: mainContentLoader
        anchors.fill: parent
        
        sourceComponent: {
            if (!authenticationChecked) {
                return loadingComponent
            } else if (!isAuthenticated) {
                return authenticationComponent
            } else {
                return qgcMainComponent
            }
        }
    }
    
    // Loading screen while checking authentication
    Component {
        id: loadingComponent
        Rectangle {
            color: qgcPal.window
            
            Column {
                anchors.centerIn: parent
                spacing: 20
                
                Image {
                    source: "/qgcimages/QGCLogoFull.png"
                    height: 100
                    fillMode: Image.PreserveAspectFit
                    anchors.horizontalCenter: parent.horizontalCenter
                }
                
                QGCLabel {
                    text: qsTr("Loading QGroundControl...")
                    font.pointSize: ScreenTools.largeFontPointSize
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }
    
    // Authentication component
    Component {
        id: authenticationComponent
        Auth.AuthenticationContainer {
            onAuthenticationComplete: function(user, token) {
                console.log("Authentication successful for user:", user.username)
                mainWindow.isAuthenticated = true
                mainWindow.currentUser = user
                mainWindow.sessionToken = token
            }
        }
    }
    
    // Main QGC interface component
    Component {
        id: qgcMainComponent
        Item {
            // This contains the original QGC interface with logout capability
            
            // Import the original QGC main interface components here
            // We'll create a simplified version first, then you can integrate the full QGC UI
            
            Rectangle {
                anchors.fill: parent
                color: qgcPal.window
                
                // Header with user info and logout
                Rectangle {
                    id: authHeader
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: ScreenTools.defaultFontPixelHeight * 3
                    color: qgcPal.toolbarBackground
                    border.color: qgcPal.globalTheme === QGCPalette.Light ? "#e1e1e1" : "#404040"
                    border.width: 1
                    
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: ScreenTools.defaultFontPixelWidth
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: ScreenTools.defaultFontPixelWidth
                        
                        QGCLabel {
                            text: qsTr("Welcome, ") + (currentUser ? currentUser.username : "User")
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        
                        QGCButton {
                            text: qsTr("Logout")
                            flat: true
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: {
                                logoutDialog.open()
                            }
                        }
                    }
                }
                
                // Main QGC content area
                Rectangle {
                    anchors.top: authHeader.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    color: qgcPal.window
                    
                    // Placeholder for QGC main interface
                    // TODO: Replace this with the actual QGC MainWindow content
                    Column {
                        anchors.centerIn: parent
                        spacing: 20
                        
                        Image {
                            source: "/qgcimages/QGCLogoFull.png"
                            height: 80
                            fillMode: Image.PreserveAspectFit
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        QGCLabel {
                            text: qsTr("QGroundControl Main Interface")
                            font.pointSize: ScreenTools.largeFontPointSize
                            font.bold: true
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        QGCLabel {
                            text: qsTr("Authentication successful! User: ") + (currentUser ? currentUser.username : "Unknown")
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        QGCLabel {
                            text: qsTr("TODO: Integrate original QGC MainWindow content here")
                            color: qgcPal.colorOrange
                            anchors.horizontalCenter: parent.horizontalCenter
                        }
                        
                        QGCButton {
                            text: qsTr("Open Flight Display (Demo)")
                            primary: true
                            anchors.horizontalCenter: parent.horizontalCenter
                            onClicked: {
                                // Demo button - you can integrate real QGC functionality
                                console.log("Opening flight display...")
                            }
                        }
                    }
                }
            }
            
            // Logout confirmation dialog
            MessageDialog {
                id: logoutDialog
                title: qsTr("Confirm Logout")
                text: qsTr("Are you sure you want to logout?")
                standardButtons: StandardButton.Yes | StandardButton.No
                onYes: {
                    mainWindow.logout()
                }
            }
        }
    }
}

// TODO: Integration Steps for Full QGC Interface
/*
To integrate the complete QGC interface:

1. Copy the content from your original src/UI/MainWindow.qml
2. Replace the placeholder content in qgcMainComponent with the original QGC content
3. Add the authentication header to the original interface
4. Ensure all original QGC imports and components are preserved
5. Test that all QGC functionality works with authentication

The current implementation provides a working authentication system that you can build upon.
*/
EOF