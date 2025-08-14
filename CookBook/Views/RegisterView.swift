//
//  RegisterView.swift
//  CookBook
//
//

import SwiftUI

struct RegisterView: View {
    
    @State var viewModel = RegisterViewModel()
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var sessionManager : SessionManager
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading){
                Text("Username")
                    .font(.system(size: 15))
                TextField("Username", text: $viewModel.username)
                    .keyboardType(.emailAddress)
                    .textFieldStyle(AuthTextFieldStyle())
                Text("Email")
                    .font(.system(size: 15))
                TextField("Email", text: $viewModel.email)
                    .keyboardType(.emailAddress)
                    .textFieldStyle(AuthTextFieldStyle())
                Text("Password")
                    .font(.system(size: 15))
                PasswordComponentView(showPassword: $viewModel.showPassword, password: $viewModel.password)
                
                Button {
                    Task{
                        if let user = await viewModel.signup(){
                            sessionManager.sessionState = .loggedIn
                        } 
                    }
                } label: {
                    Text("Signup")
                }
                .buttonStyle(PrimaryButtonStyle())
                HStack{
                    Spacer()
                    Text("Already have a account?")
                        .font(.system(size: 14))
                    Button {
                        dismiss()
                    } label: {
                        Text("Login now")
                            .font(.system(size: 14,weight: .semibold))
                    }
                    
                    Spacer()
                }
                .padding(.top,20)
                
            }
            
            .padding(.horizontal,10)
            if viewModel.isLoading{
                LoadingComponentView()
            }
        }
        .alert("Error", isPresented: $viewModel.presentAlert) {
            
        } message: {
            Text(viewModel.errorMessage)
        }

    }
}

#Preview {
    RegisterView()
        .environmentObject(SessionManager())
}
