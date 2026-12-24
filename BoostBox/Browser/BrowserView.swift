import SwiftUI

struct BrowserView: View {
    @StateObject private var model = BrowserModel()
    @State private var query = ""
    @State private var didSubmit = false
    @FocusState private var addressFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                WebView(model: model)

                if let message = model.errorMessage {
                    errorOverlay(message)
                }
            }

            if model.isLoading {
                ProgressView(value: model.progress)
                    .progressViewStyle(.linear)
            }

            bottomBar
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            topBar
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Fertig") {
                    addressFocused = false
                }
            }
        }
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.secondary)

            TextField("Suche oder Web-Adresse", text: $query)
                .textFieldStyle(.plain)
                .keyboardType(.webSearch)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.go)
                .focused($addressFocused)
                .onSubmit {
                    didSubmit = true
                    model.load(query)
                    addressFocused = false
                }

            if !query.isEmpty {
                Button {
                    query = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.secondary)
                }
                .accessibilityLabel("Eingabe löschen")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.bar)
        .onChange(of: addressFocused) { _, focused in
            // Show the real page address again when the user leaves the field
            // without submitting.
            if !focused && !didSubmit {
                query = model.address
            }
        }
        .onChange(of: model.address) { _, newAddress in
            guard !newAddress.isEmpty else { return }
            didSubmit = false
            if !addressFocused {
                query = newAddress
            }
        }
    }

    private var bottomBar: some View {
        HStack {
            Button {
                addressFocused = false
                model.goBack()
            } label: {
                Image(systemName: "chevron.backward")
            }
            .disabled(!model.canGoBack)
            .accessibilityLabel("Zurück")

            Spacer()

            Button {
                addressFocused = false
                model.goForward()
            } label: {
                Image(systemName: "chevron.forward")
            }
            .disabled(!model.canGoForward)
            .accessibilityLabel("Vorwärts")

            Spacer()

            Button {
                addressFocused = false
                model.openHome()
            } label: {
                Image(systemName: "house")
            }
            .accessibilityLabel("Startseite")

            Spacer()

            Button {
                addressFocused = false
                model.reloadOrStop()
            } label: {
                Image(systemName: model.isLoading ? "xmark" : "arrow.clockwise")
            }
            .accessibilityLabel(model.isLoading ? "Laden stoppen" : "Neu laden")
        }
        .font(.title3)
        .padding(.horizontal, 32)
        .padding(.vertical, 12)
        .background(.bar)
    }

    private func errorOverlay(_ message: String) -> some View {
        VStack(spacing: 14) {
            Image(systemName: "wifi.exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(Color.secondary)

            Text("Seite nicht erreichbar")
                .font(.headline)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(Color.secondary)
                .multilineTextAlignment(.center)

            Button("Erneut versuchen") {
                model.retry()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}

#Preview {
    BrowserView()
}
