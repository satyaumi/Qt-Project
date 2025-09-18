// AuthenticationContainer.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QGroundControl.Controls 1.0

Item {
    id: authContainer
    
    signal authenticationComplete(var user, string sessionToken)
    
    StackView {
        id: authStackView
        anchors.fill: parent
        initialItem: loginComponent
        
        Component {
            id: loginComponent
            LoginScreen {
                onLoginSuccessful: function(user, sessionToken) {
                    authContainer.authenticationComplete(user, sessionToken)
                }
                onNavigateToSignup: authStackView.push(signupComponent)
                onNavigateToForgotPassword: authStackView.push(forgotPasswordComponent)
            }
        }
        
        Component {
            id: signupComponent
            SignupScreen {
                onNavigateToLogin: authStackView.pop()
            }
        }
        
        Component {
            id: forgotPasswordComponent
            ForgotPasswordScreen {
                onNavigateToLogin: authStackView.pop()
            }
        }
    }
}