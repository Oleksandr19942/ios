//
//  TermsConditionView.swift
//  2ndOpinion
//
//  Created by Oleksandr Matviishyn on 05.06.2024.
//

import SwiftUI

struct TermsConditionView: View {
    var body: some View {
            VStack {
                Text("Terms and Conditions")
                    .font(.title)
                    .padding()
                
                ScrollView {
                    Text("""
                    Lorem ipsum dolor sit amet, consectetur adipiscing elit. Proin sit amet tristique justo, nec posuere dolor. Praesent luctus, libero vel facilisis volutpat, orci velit blandit nisl, non efficitur risus nisl ac risus. Nulla facilisi. Pellentesque habitant morbi tristique senectus et netus et malesuada fames ac turpis egestas. Suspendisse potenti.

                    Integer nec odio ac metus interdum vestibulum. Vivamus a dapibus leo. Suspendisse potenti. Sed convallis risus nec justo vulputate mollis. Sed nec ex nec nisl auctor blandit. Maecenas eget dui id nisi tincidunt finibus. Curabitur in risus nisi. Aenean consequat orci id magna luctus bibendum.

                    Phasellus nec vestibulum elit. Duis vel nunc at arcu tincidunt vestibulum. Cras scelerisque urna at magna vehicula feugiat. Vestibulum malesuada quam quis ex ultricies, ut luctus erat congue. Nam et orci ac nisi aliquam gravida. Aenean tincidunt mi at nulla vehicula, ac fermentum nunc venenatis. Morbi gravida diam ac nulla tempor, non commodo lectus vehicula.

                    Donec ut dui nec orci suscipit feugiat. Sed quis libero et tortor egestas convallis. Curabitur dictum, sapien ut malesuada dapibus, orci enim vehicula nisi, et sodales nisi risus vel purus. Suspendisse condimentum cursus nibh. Integer non risus sit amet nulla venenatis volutpat. Phasellus non nisl id nunc hendrerit bibendum. Aliquam a dapibus lorem. In hac habitasse platea dictumst.

                    Nullam id magna velit. Pellentesque id diam nec nulla commodo luctus. Nulla facilisi. Ut sodales urna a sapien ornare, a dignissim justo malesuada. Integer maximus risus felis, id facilisis lorem pellentesque vel. Integer finibus nisl ligula, non volutpat nisi eleifend at. Nullam porttitor turpis eget bibendum fermentum. Curabitur id arcu dolor. Cras nec dapibus nulla. Curabitur scelerisque, est at varius dictum, elit erat fermentum nulla, a tempor odio metus nec lectus. Suspendisse quis ipsum vitae ligula tristique volutpat id a lacus.
                    """)
                    .padding()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.white)
        }
}

#Preview {
    TermsConditionView()
}
