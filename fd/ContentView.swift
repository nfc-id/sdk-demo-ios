//
//  ContentView.swift
//  fd
//
//  Created by Alberto Calderón on 24-12-24.
//

import SwiftUI
import sdk

struct ContentView: View {
    
    let endpoint = amparoConfiguration()
    @State private var isModalPresented = false
    @State private var path: [Int] = []
   
    var body: some View {
            VStack {

                Text("SDK Demo")
                Text(endpoint)
                
                
                Button("Open Modal") {
                    path.append(1)
                }
                .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                
            }
            .padding()
            .fullScreenCover(
                isPresented: Binding(
                    get: { !path.isEmpty },
                    set: { if !$0 { path = [] } }
                )
            ) {
                AmparoWrapper(step: 1, path: $path)
            }
    }
    
}

func amparoConfiguration() -> String{
    
    let config = AmparoIdConfig(
        sdkApiKey: "APIKEY",
        baseUrl: "BASEURL",
        ksmKey: "KSM",
        skmKey: "SDK",
        eCert: "ENCODED CERT", resultCallback: {result in
                print("The flux response is : \(result)")
        })

    config.defaultCountry = "URY"
    config.helpMessageTime = 500
    config.mainColor = Color(red: 0.0047, green: 0.847, blue: 0.44)
    config.contactButtonText = "Call us"
    config.timeMessageTitle = "Need Help?"
    config.timeMessageCloseButtonText = "No, thanks"
    config.contactSupport = {
        WhatsappConn.openChatWith(phoneNumber: "+5690303456")
    }
    AmparoId.setConfig(config: config)
    
    return AmparoId.amparoCheck()
}

#Preview {
    ContentView()
}

