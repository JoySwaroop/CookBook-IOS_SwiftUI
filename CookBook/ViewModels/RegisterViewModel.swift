//
//  RegisterViewModel.swift
//  CookBook
//
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

@Observable
class RegisterViewModel{
    var username = ""
    var email = ""
    var showPassword = false
    var password = ""
    var isLoading = false
    var errorMessage = ""
    var presentAlert = false
    
    func signup() async -> User? {
        
        guard validateUsername() else {
            errorMessage = "User Name must be Greater than 3 characters and less than 25 Characters"
            presentAlert = true
            return nil
        }
        isLoading = true
        
        guard let usernameDocument = try? await Firestore.firestore().collection("users").whereField("username", isEqualTo: username).getDocuments() else{
            errorMessage = "Something Went Wrong"
            presentAlert = true
            isLoading = false
            return nil
            
        }
        guard usernameDocument.documents.count == 0 else{
            errorMessage = "Username already exists"
            presentAlert = true
            isLoading = false
            return nil
        }
        
        
        do{
            
            let result = try await Auth.auth().createUser(withEmail: email, password: password)
            let userId = result.user.uid
//            let userData : [String:Any] = [
//                "username":username,
//                "email" : email
            //            ]
            let user = User(username: username, email: email, id: userId)
            try Firestore.firestore().collection("users").document(userId).setData(from: user )
            isLoading = false
            return user
            
        }catch(let error) {
            errorMessage = "Sign Up Failed"
            let errorCode = error._code
            if let authErrorCode = AuthErrorCode(rawValue: errorCode){
                switch authErrorCode{
                case .emailAlreadyInUse :
                    errorMessage = "Email Already in Use"
                    
                case .invalidEmail :
                    errorMessage = "Invalid Email"
                
                case .weakPassword :
                    errorMessage = "Weak Password"
                default :
                    break
                }
            }
            presentAlert = true
            isLoading = false
            return nil
        }
        
    }
    
    func validateUsername() -> Bool {
        
        guard username.count >= 3 && username.count < 25 else {
            return false
        }
        return true
    }
    
    
}
