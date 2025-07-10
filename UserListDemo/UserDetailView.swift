//
//  UserDetailView.swift
//  UserListDemo
//
//  Created by bo on 2025/7/10.
//

import SwiftUI

struct UserDetailView: View {
    var user: User

    var body: some View {
        VStack(spacing: 16) {
            Text(user.name)
                .font(.largeTitle)
                .bold()

            Text("用户名: \(user.username)")
                .font(.title2)
            
            Text("电子邮件: \(user.email)")
                .font(.title3)

            Divider()

            Text("地址:")
                .font(.headline)
            Text("\(user.address.street), \(user.address.suite), \(user.address.city), \(user.address.zipcode)")
                .font(.body)

            Text("电话: \(user.phone)")
                .font(.body)

            Text("网站: \(user.website)")
                .font(.body)

            Text("公司: \(user.company.name)")
                .font(.headline)
            Text("\(user.company.catchPhrase)")
                .font(.body)

            Spacer()
        }
        .padding()
        .navigationTitle("用户详情")
    }
}

struct UserDetailView_Previews: PreviewProvider {
    static var previews: some View {
        let sampleUser = User(
            id: 1,
            name: "Leanne Graham",
            username: "Bret",
            email: "Sincere@april.biz",
            address: Address(
                street: "Kulas Light",
                suite: "Apt. 556",
                city: "Gwenborough",
                zipcode: "92998-3874",
                geo: Geo(lat: "-37.3159", lng: "81.1496")
            ),
            phone: "1-770-736-8031 x56442",
            website: "hildegard.org",
            company: Company(
                name: "Romaguera-Crona",
                catchPhrase: "Multi-layered client-server neural-net",
                bs: "harness real-time e-markets"
            )
        )
        UserDetailView(user: sampleUser)
    }
}
