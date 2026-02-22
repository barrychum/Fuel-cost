import SwiftUI

/// version 1.1
/// The main view of the Fuel Cost Calculator application.
/// It provides a user interface for entering trip details and calculating the fuel cost.
struct ContentView: View {
    // MARK: - State Variables
    
    // @State properties automatically update the view when their value changes.
    // They store the user input and the calculated result.
    @State private var mpgString: String = ""
    @State private var fuelPriceString: String = ""
    @State private var tripDistanceString: String = ""
    @State private var estimatedCost: String = ""
    
    // A state variable to control the visibility of the result.
    @State private var isResultVisible: Bool = false
    
    // A state variable for the MPG picker selection
    @State private var selectedGallonType: String = "Miles per UK gallon"
    
    // A state variable for the trip distance unit selection
    @State private var selectedDistanceUnit: String = "Miles"
    
    // A new state variable for the fuel price unit selection
    @State private var selectedFuelPriceUnit: String = "Pence per Litre"
    
    // MARK: - Computed Properties
    
    /// Converts the user's MPG input string to a Double, if possible.
    private var mpg: Double {
        return Double(mpgString) ?? 0.0
    }
    
    /// Converts the user's fuel price input string to a Double, if possible.
    private var fuelPrice: Double {
        return Double(fuelPriceString) ?? 0.0
    }
    
    /// Converts the user's trip distance input string to a Double, if possible.
    private var tripDistance: Double {
        let distance = Double(tripDistanceString) ?? 0.0
        // Convert the distance to miles if the unit is set to Kilometers
        if selectedDistanceUnit == "Kilometers" {
            // 1 km = 0.621371 miles
            return distance * 0.621371
        }
        return distance
    }
    
    /// Converts MPG to Litres per 100km for display based on the selected gallon type.
    private var litresPer100km: Double {
        if selectedGallonType == "Miles per UK gallon" {
            // Conversion factor from MPG (Miles per Imperial Gallon) to L/100km is ~282.48.
            let conversionFactor = 282.481909
            guard mpg > 0 else { return 0.0 }
            return conversionFactor / mpg
        } else if selectedGallonType == "Miles per US gallon" {
            // Conversion factor from MPG (Miles per US Gallon) to L/100km is ~235.21.
            let conversionFactor = 235.214583
            guard mpg > 0 else { return 0.0 }
            return conversionFactor / mpg
        } else { // Litres per 100km
            return mpg
        }
    }
    
    // MARK: - App Version
    // This computed property gets the app version and build number from the info.plist file.
    private var appVersion: String {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "N/A"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "N/A"
        return "Version \(version).\(build)"
    }
    
    // MARK: - Body
    
    var body: some View {
        VStack(spacing: 20) {
            // App Title
            Text("Trip Fuel Cost Calculator")
                .font(.title)
                .fontWeight(.bold)
                .padding(.bottom, 20)
            
            // Input Fields
            Group {
                // The MPG input field and unit picker on a single line
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text("Efficiency")
                            .frame(width: 80, alignment: .leading) // Fixed width for alignment
                        Picker("Select MPG", selection: $selectedGallonType) {
                            Text("Miles/UK gallon").tag("Miles per UK gallon")
                            Text("Miles/US gallon").tag("Miles per US gallon")
                            Text("Liters/100km").tag("Liters per 100km")
                        }
                        .pickerStyle(.menu)
                        .font(.headline)
                        .foregroundColor(.black)
                        
                        Spacer()
                        
                        TextField("e.g. 60", text: $mpgString)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .frame(width: 100)
                    }
                    
                    // Use .onChange to reset the result visibility when a field is edited
                    .onChange(of: mpgString) { _ in
                        isResultVisible = false
                    }
                    .onChange(of: selectedGallonType) { _ in
                        isResultVisible = false
                    }
                    
                    // Litre per 100km display.
                    HStack {
                        Spacer()
                        Text(String(format: "%.2f L/100km", litresPer100km))
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                }
                .padding(.horizontal)
                
                // Fuel Price Input Field with new Picker
                HStack {
                    Text("Fuel Price")
                        .frame(width: 80, alignment: .leading) // Fixed width for alignment
                    Picker("Select Price Unit", selection: $selectedFuelPriceUnit) {
                        Text("Pence/Litre").tag("Pence per Litre")
                        Text("Cents/Liter").tag("Cents per Liter")
                        Text("Dollar/Litre").tag("Dollar per Litre")
                    }
                    .pickerStyle(.menu)
                    .font(.headline)
                    .foregroundColor(.black)
                    
                    Spacer()
                    
                    TextField("e.g. 130", text: $fuelPriceString)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 100)
                }
                // Use .onChange to reset the result visibility when a field is edited
                .onChange(of: fuelPriceString) { _ in
                    isResultVisible = false
                }
                .onChange(of: selectedFuelPriceUnit) { _ in
                    isResultVisible = false
                }
                .padding(.horizontal)
                
                // Trip Distance Input Field with new Picker
                HStack {
                    Text("Distance")
                        .frame(width: 80, alignment: .leading) // Fixed width for alignment
                    Picker("Select Distance", selection: $selectedDistanceUnit) {
                        Text("Miles").tag("Miles")
                        Text("Kilometers").tag("Kilometers")
                    }
                    .pickerStyle(.menu)
                    .font(.headline)
                    .foregroundColor(.black)
                    
                    Spacer()
                    
                    TextField("e.g., 20", text: $tripDistanceString)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(width: 100)
                }
                // Use .onChange to reset the result visibility when this field is edited
                .onChange(of: tripDistanceString) { _ in
                    isResultVisible = false
                }
                .onChange(of: selectedDistanceUnit) { _ in
                    isResultVisible = false
                }
                .padding(.horizontal)
            }
            
            // Calculate Button
            Button(action: calculateCost) {
                Text("Calculate Cost")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding()
            
            // Result Display
            VStack(spacing: 5) {
                Text("Estimated Cost:")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                // The calculated value is displayed here.
                Text(estimatedCost)
                    .font(.system(size: 40, weight: .heavy, design: .rounded))
                    .foregroundColor(.blue)
            }
            // Use the new state variable to control the result's opacity
            .opacity(isResultVisible ? 1 : 0)
            .animation(.easeIn, value: isResultVisible)
            
            Spacer()
            
            // The new version label at the bottom of the view.
            Text(appVersion)
                .font(.footnote)
                .foregroundColor(.gray)
        }
        .padding()
    }
    
    // MARK: - Calculation Function
    
    /// Calculates the estimated fuel cost based on the input values.
    func calculateCost() {
        // Set the result to visible before starting the calculation.
        isResultVisible = true
        
        // Simple validation to ensure all inputs are valid and positive.
        guard mpg > 0, fuelPrice > 0, tripDistance > 0 else {
            // If any input is invalid, set a message to the user.
            estimatedCost = "Invalid Input"
            // Keep the result visible to show the error message.
            return
        }
        
        // Convert miles per gallon to litres per 100km for a consistent calculation.
        let litresPer100km_Calc: Double
        if selectedGallonType == "Miles per UK gallon" {
            // 1 UK gallon per mile = 282.48 Litres per 100km
            litresPer100km_Calc = 282.481909 / mpg
        } else if selectedGallonType == "Miles per US gallon" {
            // 1 US gallon per mile = 235.21 Litres per 100km
            litresPer100km_Calc = 235.214583 / mpg
        } else { // Liters per 100km
            litresPer100km_Calc = mpg
        }
        
        // Calculate the total litres needed for the trip.
        // The tripDistance is already converted to miles, so we need to convert it to km.
        let tripDistance_km = tripDistance / 0.621371
        let litresNeeded = litresPer100km_Calc * (tripDistance_km / 100)
        
        // Calculate the total cost based on the fuel price unit.
        let totalCost: Double
        if selectedFuelPriceUnit == "Pence per Litre" {
            // If the price is in pence, the total cost is in pence.
            totalCost = litresNeeded * fuelPrice
            // Convert to pounds and format the string.
            estimatedCost = String(format: "£%.2f", totalCost / 100)
        } else if selectedFuelPriceUnit == "Cents per Liter" {
            // If the price is in cents, the total cost is in cents.
            totalCost = litresNeeded * fuelPrice
            // Convert to dollars and format the string.
            estimatedCost = String(format: "$%.2f", totalCost / 100)
        } else { // "Dollar per Litre"
            // If the price is in dollars, the total cost is in dollars.
            totalCost = litresNeeded * fuelPrice
            estimatedCost = String(format: "$%.2f", totalCost)
        }
    }
}

// Preview Provider for SwiftUI Canvas in Xcode.
struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

