//
//  SessionManager.swift
//  CookBook
//
//

import Foundation
import FirebaseAuth
import FirebaseCore

class SessionManager : ObservableObject {
    
    @Published var sessionState : SessionState = .loggedOut
    @Published var currentUser : User?
    
    init() {
        if FirebaseApp.allApps == nil {
            FirebaseApp.configure()
        }
        if Auth.auth().currentUser != nil {
            sessionState = .loggedIn
        }else{
            sessionState = .loggedOut
        }
    }
    
    
}
