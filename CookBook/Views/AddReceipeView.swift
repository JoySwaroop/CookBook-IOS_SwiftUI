//
//  AddReceipeView.swift
//  CookBook
//
//

import SwiftUI
import PhotosUI

struct AddReceipeView: View {
    
    @StateObject var viewModel = AddReceipeViewModel()
    @StateObject var imageLoaderViewModel = ImageLoaderViewModel()
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        ZStack {
            VStack(alignment: .leading){
                Text("Whats New")
                    .font(.system(size: 26,weight: .bold))
                    .padding(.top,20)
                ZStack{
                    ZStack{
                        RoundedRectangle(cornerRadius: 6)
                            .fill(.primaryFormEntry)
                            .frame(height: 200)
                        Image(systemName: "photo.fill")
                    }
                    if let displayedRecepieImage = viewModel.displayedRecepieImage {
                        displayedRecepieImage
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            .clipped()
                    }
                }
                .onTapGesture {
                    viewModel.showImageOptions = true
                }
                Text("Receipe Name")
                    .font(.system(size: 18,weight: .semibold))
                    .padding(.top)
                TextField("Recepie Name", text: $viewModel.receipeName)
                    .textFieldStyle(CapsuleTextFieldStyle())
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                
                Text("Preparation Time")
                    .font(.system(size: 18,weight: .semibold))
                    .padding(.top)
                Picker(selection: $viewModel.preparationTime) {
                    ForEach(0...120,id: \.self) { time in
                        if time % 5 == 0 {
                            Text("\(time) mins")
                                .font(.system(size: 15))
                                .tag(time)
                        }
                        
                    }
                } label: {
                    Text("Prep Time")
                }
                Text("Cooking Instructions")
                    .font(.system(size: 18,weight: .semibold))
                    .padding(.top)
                TextEditor(text: $viewModel.instructions)
                    .frame(height: 150)
                    .background(.primaryFormEntry)
                    .scrollContentBackground(.hidden)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                
                Button {
                    Task{
                        if let imageURL = await viewModel.upload() {
                            viewModel.addReceipe(imageURL: imageURL){
                                success in
                                if success {
                                    dismiss()
                                }
                            }
                        }
                        
                         
                        
                    }
                    
                } label: {
                    Text("Add Receipe")
                    
                }.buttonStyle(PrimaryButtonStyle())
                
                
                
                
                
                
                Spacer()
            }
            .padding(.horizontal)
            .photosPicker(isPresented: $viewModel.showLibrary, selection:$imageLoaderViewModel.imageSelection,matching:.images, photoLibrary: .shared())
            .onChange(of: imageLoaderViewModel.imageToUpload, { _, newValue in
                if let newValue = newValue {
                    viewModel.displayedRecepieImage = Image(uiImage: newValue)
                    viewModel.receipeImage = newValue
                    
                }
            })
            .confirmationDialog("Upload an Image to your receipe", isPresented: $viewModel.showImageOptions, titleVisibility: .visible) {
                Button {
                    viewModel.showLibrary = true
                } label: {
                    Text("Upload From Library")
                }
                Button {
                    viewModel.showCamera = true
                } label: {
                    Text("Upload From Camera")
                }
                
            }
            .fullScreenCover(isPresented: $viewModel.showCamera) {
                CameraPicker { image in
                    viewModel.displayedRecepieImage = Image(uiImage: image)
                    viewModel.receipeImage = image
                }
            }
            if viewModel.isuploading{
                ProgressComponentView(value: $viewModel.uploadProgress)
            }
            if viewModel.isLoading{
                LoadingComponentView()
            }
        }
        .alert(viewModel.alertTitle, isPresented: $viewModel.showAlert) {
            Button {
                
            } label: {
                Text("OK")
            }

        } message: {
            Text(viewModel.alertMessage)
        }

    }
}

#Preview {
    AddReceipeView()
}
