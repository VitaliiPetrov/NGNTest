import SwiftUI


final class AppState: ObservableObject {
    @Published var isSubscribed = false
    @Published var showPaywall = true
}


enum SubscriptionPlan: String, CaseIterable {
    case yearly
    case monthly
    
    var title: String {
        switch self {
        case .yearly: return "Yearly"
        case .monthly: return "Monthly"
        }
    }
    
    var price: String {
        switch self {
        case .yearly: return "$129.99"
        case .monthly: return "$14.99"
        }
    }
    
    var subtitle: String {
        switch self {
        case .yearly:
            return "$10.83 / month | Save 30%"
        case .monthly:
            return "7-day free trial, then billed monthly"
        }
    }
    
    var isBestValue: Bool {
        self == .yearly
    }
}


final class PaywallViewModel: ObservableObject {
    @Published var selectedPlan: SubscriptionPlan = .monthly
    @Published var showAlert = false
    @Published var alertMessage = ""
    @Published var cameFromClose = false
    
    var appState: AppState?
    
    func select(plan: SubscriptionPlan) {
        selectedPlan = plan
    }
    
    func continueTapped() {
        print("Purchase: \(selectedPlan)")
        appState?.isSubscribed = true
        appState?.showPaywall = false
    }
    
    func restorePurchases() {
        alertMessage = "Restore purchases tapped"
        print("Restore tapped")
        showAlert = true
    }
    
    func openTerms() {
        if let url = URL(string: "https://google.com") {
            UIApplication.shared.open(url)
        }
    }
    
    func openPrivacy() {
        if let url = URL(string: "https://google.com") {
            UIApplication.shared.open(url)
        }
    }
}


struct RootView: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        if appState.showPaywall {
            PaywallScreen()
        } else {
            MainScreen()
        }
    }
}


struct PaywallScreen: View {
    @StateObject private var vm = PaywallViewModel()
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        ZStack {
            Image("back")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    HStack {
                        Spacer()
                        Button {
                            vm.cameFromClose = true
                            appState.showPaywall = false
                            print("Close tapped")
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                                .font(.title)
                        }
                        .padding(.trailing, 20)
                        .padding(.top, 40)
                    }
                    
                    Spacer(minLength: 90)
                    
                    Text("Premium Bricks")
                        .font(.title2.bold())
                    
                    Text("A curated crate of LEGO pieces, delivered \nto your door every month.")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    VStack(alignment: .leading, spacing: 10) {
                        FeatureRow(icon: "piece", title: "500+ curated pieces", subtitle: "Hand-picked for each build set")
                        FeatureRow(icon: "shipping", title: "Free shipping, monthly", subtitle: "New crate at your door every month")
                        FeatureRow(icon: "guide", title: "Exclusive build guides", subtitle: "Step-by-step in the companion app")
                        FeatureRow(icon: "check", title: "Cancel anytime", subtitle: "No questions, no fees")
                    }
                    .padding(.horizontal)
                    
                    VStack(spacing: 12) {
                        ForEach(SubscriptionPlan.allCases, id: \.self) { plan in
                            PlanRow(
                                plan: plan,
                                isSelected: vm.selectedPlan == plan
                            ) {
                                vm.select(plan: plan)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    Button {
                        vm.continueTapped()
                    } label: {
                        Text(vm.selectedPlan == .monthly ? "Start Free Trial" : "Continue")
                            .bold()
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(14)
                    }
                    .padding(.horizontal)
                    
                    Text("Auto-renews at the price above until canceled in Settings. Cancel at least 24h before renewal.")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    HStack(spacing: 20) {
                        Button("Restore Purchases") {
                            vm.restorePurchases()
                        }
                        
                        Button("Terms of Use") {
                            vm.openTerms()
                        }
                        
                        Button("Privacy Policy") {
                            vm.openPrivacy()
                        }
                    }
                    .font(.footnote)
                    .padding(.bottom, 30)
                    Rectangle()
                        .foregroundColor(.clear)
                        .frame(height: 15)
                }
            }
            .alert("Action", isPresented: $vm.showAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(vm.alertMessage)
            }
        }
        .onAppear {
            vm.appState = appState
        }
    }
}


struct MainScreen: View {
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        VStack(spacing: 20) {
            
            if appState.isSubscribed {
                Text("Welcome")
                    .font(.title)
                
                Button("Continue") {
                    print("you are subscribed")
                }
            } else {
                Button("Hello, first subscribe to use app!") {
                    appState.showPaywall = true
                }
            }
        }
    }
}


struct FeatureRow: View {
    let icon: String
    let title: String
    let subtitle: String
    
    var body: some View {
        HStack(alignment: .top) {
            Image(icon)
                .resizable()
                .scaledToFit()
                .frame(width: 32, height: 32)
            
            VStack(alignment: .leading) {
                Text(title).font(.footnote).bold()
                Text(subtitle)
                    .font(.footnote)
                    .foregroundColor(.gray)
            }
        }
    }
}

struct PlanRow: View {
    let plan: SubscriptionPlan
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(isSelected ? .blue : .gray)
                
                VStack(alignment: .leading) {
                    HStack {
                        Text(plan.title)
                            .foregroundColor(.black)
                            .bold()
                        
                        if plan.isBestValue {
                            Text("BEST VALUE")
                                .font(.caption2)
                                .padding(4)
                                .background(Color.green)
                                .foregroundColor(.white)
                                .cornerRadius(6)
                        }
                    }
                    
                    Text(plan.subtitle)
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text(plan.price)
                    .foregroundColor(.black)
                    .bold()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
            )
        }
    }
}
