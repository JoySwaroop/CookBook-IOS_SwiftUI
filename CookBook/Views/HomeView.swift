//
//  HomeView.swift
//  CookBook
//

import SwiftUI

struct HomeView: View {
    
    @EnvironmentObject var sessionManager : SessionManager
    @StateObject var viewModel = HomeViewModel()
    
    fileprivate func ReceipeRow(receipe:Receipe) -> some View {
        VStack(alignment: .leading){
            
            AsyncImage(url: URL(string: receipe.image)) { image in
                image.resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: itemWidth,height: itemHeight)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .clipped()
                
            } placeholder: {
                VStack{
                    ProgressView()
                }
                .frame(width: itemWidth,height: itemHeight)
            }
            Text(receipe.name)
                .lineLimit(1)
                .font(.system(size: 15,weight: .semibold))
                .foregroundStyle(.black)
            
            
        }
    }
    
    let spacing : CGFloat = 10
    let padding: CGFloat = 10
    
    let columns = [
        GridItem(.flexible(),spacing: 10),
        GridItem(.flexible(),spacing: 10),
        GridItem(.flexible(),spacing: 10)
    
    ]
    
    var itemWidth : CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        return (screenWidth - (spacing * 2) - (padding * 2)) / 3
    }
    
    var itemHeight : CGFloat {
        return CGFloat(1.5) * itemWidth
    }
    
    
    var body: some View {
        NavigationStack {
            VStack {
                ScrollView {
                    LazyVGrid(columns: columns) {
                        ForEach(viewModel.recepies) { recepie in
                            NavigationLink {
                                ReceipeDetailView(receipe: recepie)
                            } label: {
                                ReceipeRow(receipe: recepie)
                            }

                            
                        }
                    }.padding(padding)
                }
                Spacer()
                Button {
                    viewModel.showAddRecepieView = true
                } label: {
                    Text("Add Recepie")
                    
                }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.showSignOutAlert = true
                    } label: {
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(.black)
                    }
                    
                }
            }
            .alert("Are You Sure You Would like to LogOut", isPresented: $viewModel.showSignOutAlert) {
                Button("Sign Out", role: .destructive) {
                    
                    if viewModel.signOut(){
                        sessionManager.sessionState = .loggedOut
                    }
                    
                }
                Button("Cancel", role: .cancel) {
                    
                }
                
            }
        }
        .task {
            await viewModel.fetchReceipes()
        }
        .sheet(isPresented: $viewModel.showAddRecepieView) {
            AddReceipeView()
        }
        
    }
    
    
}

#Preview {
    HomeView()
        .environmentObject(SessionManager())
}


