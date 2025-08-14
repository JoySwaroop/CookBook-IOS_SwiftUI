//
//  ReceipeViewModel.swift
//  CookBook
//
//

import Foundation
import SwiftUI
import FirebaseStorage
import FirebaseAuth
import FirebaseFirestore

class AddReceipeViewModel: ObservableObject {
    
    @Published var receipeName = ""
    @Published var preparationTime = 0
    @Published var instructions = ""
    @Published var showImageOptions = false
    @Published var showLibrary =  false
    @Published var displayedRecepieImage : Image?
    @Published var showCamera =  false
    @Published var receipeImage: UIImage?
    @Published var uploadProgress : Float = 0
    @Published var isuploading = false
    @Published var isLoading = false
    @Published var showAlert = false
    @Published var alertTitle = ""
    @Published var alertMessage = ""
    
    func addReceipe(imageURL:URL,handler: @escaping (_ success:Bool) -> Void){
        
        guard let userId = Auth.auth().currentUser?.uid else{
            createAlert(title: "Not Signed In", message: "Please Sign In")
            handler(false)
            return
        }
        guard receipeName.count >= 2 else {
            createAlert(title:"Invalid Recipes Name" , message: "Recipes name must be 2 or more Characters.")
            handler(false)
            return
        }
        guard instructions.count >= 5 else{
            createAlert(title: "Invalid Instructions", message: "Instructions must be 2 or more Characters.")
            handler(false)
            return
        }
        guard preparationTime != 0 else{
            createAlert(title: "Invalid Prepration Time", message: "Prepration time must be greater than 0 Minutes")
            handler(false)
            return
        }
        isLoading = true
        let ref = Firestore.firestore().collection("recipes").document()
        
        let receipe = Receipe(id: ref.documentID, name: receipeName, image: imageURL.absoluteString, instructions: instructions, time: preparationTime,userId: userId)
        do{
            try Firestore.firestore().collection("recipes").document(ref.documentID).setData(from: receipe) { error in
                self.isLoading = false
                if let error = error {
                    self.createAlert(title: "Could Not Save Recipe", message: "Please Try again later")
                    handler(false)
                    print(error.localizedDescription)
                    return
                }
                handler(true)
                
            }
            
        }catch{
            createAlert(title: "Could Not Save Recipe", message: "Please Try again later")
            isLoading = false
            handler(false)
        }
        
    }
    
    private func createAlert(title:String,message: String,){
        alertTitle = title
        alertMessage = message
        showAlert = true
    }
    
    func upload() async -> URL? {
        
        guard let userId = Auth.auth().currentUser?.uid else {
            return nil
        }
        guard let receipeImage = receipeImage ,let imageData = receipeImage.jpegData(compressionQuality: 0.7) else{
            createAlert(title: "Image Upload Failed", message: "Your recipe image could not be Uploaded.")
            return nil
        }
        
        
        
        let imageID = UUID().uuidString.lowercased().replacingOccurrences(of: "-", with: "_")
        let imageName = "\(imageID).jpg"
        let imagePath = "images/\(userId)/\(imageName)"
        let storageRef = Storage.storage().reference(withPath: imagePath)
        
        let metaData = StorageMetadata()
        metaData.contentType = "image/jpg"
        isuploading = true
        do{
           let _ = try await storageRef.putDataAsync(imageData, metadata: metaData) { progress in
                if let progress = progress {
                    let percentComplete = Float(progress.completedUnitCount/progress.totalUnitCount)
                    self.uploadProgress = percentComplete
                }
               
            }
            isuploading = false
            let dowloadURL = try await  storageRef.downloadURL()
            return dowloadURL
        }catch{
            createAlert(title: "Image Upload Failed", message: "Your recipe image could not be Uploaded.")
            isuploading = false
            return nil
        }
        
        
    }
   
    
    
}
