//
//  LoginViewModel.swift
//  CookBook
//
//

import Foundation
import SwiftUI
import FirebaseAuth
import FirebaseFirestore

class LoginViewModel : ObservableObject {
    
    @Published var presentRegisterView = false
    
    @Published var password = ""
    @Published var email = ""
    @Published var showPassword = false
    @Published var errorMessage = ""
    @Published var presentAlert = false
    @Published var isLoading = false
    
    
    func login()async -> User? {
        isLoading = true
        do{
           let reseult = try await Auth.auth().signIn(withEmail: email, password: password)
           let user = try await Firestore.firestore().collection("users").document(reseult.user.uid).getDocument(as: User.self)
        isLoading = false
            return user
        }catch(let error){
            isLoading = false
            errorMessage = "Login Failed"
            let errorCode = error._code
            if let authErrorCode = AuthErrorCode(rawValue: errorCode){
                switch authErrorCode{
                case .wrongPassword :
                    errorMessage = "Wrong Password"
                    
                case .invalidEmail :
                    errorMessage = "Wrong Email"
                    
                default:
                    break
                }
            }
            
        }
        presentAlert = true
        return nil
    }
    
    
}
