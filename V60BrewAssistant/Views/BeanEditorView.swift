import SwiftUI

struct BeanEditorView: View {
    @EnvironmentObject var beanStore: BeanStore
    @EnvironmentObject var settings:  SettingsStore
    @Environment(\.dismiss) private var dismiss

    let existing: CoffeeBean?

    @State private var bean: CoffeeBean
    @State private var capturedImage: UIImage?

    // Image picking
    @State private var showSourceSheet = false
    @State private var imageSource: ImagePicker.Source = .camera
    @State private var showImagePicker = false

    // Scanning state
    @State private var isScanning     = false
    @State private var scanCompleted  = false

    // Flavor text (comma-separated)
    @State private var flavorText = ""

    // MARK: - Init

    init(existing: CoffeeBean? = nil) {
        self.existing = existing
        _bean = State(initialValue: existing ?? CoffeeBean())
    }

    private var isNew: Bool   { existing == nil }
    private var canSave: Bool {
        !bean.roaster.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
        !bean.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            Form {
                photoSection
                basicInfoSection
                originSection
                flavorSection
                detailsSection
                notesSection
            }
            .scrollContentBackground(.hidden)
            .background(Color.brewBackground.ignoresSafeArea())
            .navigationTitle(isNew ? settings.t("bean.addBean") : settings.t("bean.editBean"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(settings.t("profile.cancel")) { dismiss() }
                        .foregroundColor(.brewSecondary)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(settings.t("profile.save")) { saveBeanAndDismiss() }
                        .font(.brewHeadline)
                        .foregroundColor(canSave ? .brewBrown : .brewSecondary)
                        .disabled(!canSave)
                }
            }
        }
        // Source action sheet
        .confirmationDialog(settings.t("bean.photo"),
                            isPresented: $showSourceSheet,
                            titleVisibility: .visible) {
            if UIImagePickerController.isSourceTypeAvailable(.camera) {
                Button(settings.t("bean.camera")) {
                    imageSource = .camera
                    showImagePicker = true
                }
            }
            Button(settings.t("bean.library")) {
                imageSource = .photoLibrary
                showImagePicker = true
            }
            if capturedImage != nil || bean.photoData != nil {
                Button(settings.t("bean.removePhoto"), role: .destructive) {
                    capturedImage  = nil
                    bean.photoData = nil
                }
            }
            Button(settings.t("profile.cancel"), role: .cancel) {}
        }
        // Image picker sheet
        .sheet(isPresented: $showImagePicker) {
            ImagePicker(source: imageSource, selectedImage: $capturedImage)
        }
        // Trigger OCR whenever a new image is captured
        .onChange(of: capturedImage) { newImage in
            guard let image = newImage else { return }
            bean.photoData = image.jpegData(compressionQuality: 0.72)
            startScan(image: image)
        }
        .onAppear {
            flavorText = bean.flavorNotes.joined(separator: ", ")
        }
    }

    // MARK: - Photo Section

    private var photoSection: some View {
        Section {
            ZStack(alignment: .bottom) {
                // Background image or placeholder
                Group {
                    if let captured = capturedImage {
                        Image(uiImage: captured)
                            .resizable()
                            .scaledToFill()
                    } else if let data = bean.photoData, let img = UIImage(data: data) {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFill()
                    } else {
                        // Placeholder
                        ZStack {
                            Color.brewInputBg
                            VStack(spacing: 10) {
                                Image(systemName: "camera.viewfinder")
                                    .font(.system(size: 46))
                                    .foregroundColor(.brewTan)
                                Text(settings.t("bean.scanBag"))
                                    .font(.brewBody)
                                    .foregroundColor(.brewSecondary)
                                Text("Tap to scan your coffee bag label")
                                    .font(.brewCaption)
                                    .foregroundColor(.brewSecondary.opacity(0.7))
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipped()

                // Scanning overlay
                if isScanning {
                    Rectangle()
                        .fill(Color.black.opacity(0.55))
                        .frame(height: 220)
                    VStack(spacing: 10) {
                        ProgressView()
                            .scaleEffect(1.2)
                            .tint(.white)
                        Text(settings.t("bean.scanning"))
                            .font(.brewBody)
                            .foregroundColor(.white)
                    }
                }

                // Scan-complete badge
                if scanCompleted {
                    HStack {
                        Spacer()
                        Label(settings.t("bean.scanSuccess"), systemImage: "checkmark.circle.fill")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Capsule().fill(Color.green.opacity(0.85)))
                            .padding(12)
                    }
                }

                // Camera icon overlay (when photo exists)
                if (capturedImage != nil || bean.photoData != nil) && !isScanning {
                    HStack {
                        Spacer()
                        Image(systemName: "camera.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.85))
                            .shadow(color: .black.opacity(0.3), radius: 4, y: 2)
                            .padding(12)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .onTapGesture { showSourceSheet = true }
            .animation(.easeInOut(duration: 0.3), value: isScanning)
            .animation(.easeInOut(duration: 0.3), value: scanCompleted)
        } header: {
            Text(settings.t("bean.photo"))
        }
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        .listRowBackground(Color.clear)
    }

    // MARK: - Basic Info Section

    private var basicInfoSection: some View {
        Section {
            HStack {
                Text(settings.t("bean.roaster")).font(.brewBody)
                Spacer()
                TextField(settings.t("bean.roasterPlaceholder"),
                          text: $bean.roaster)
                    .font(.brewBody)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(.brewBrown)
            }
            HStack {
                Text(settings.t("bean.name")).font(.brewBody)
                Spacer()
                TextField(settings.t("bean.namePlaceholder"),
                          text: $bean.name)
                    .font(.brewBody)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(.brewBrown)
            }
        } header: {
            Text(settings.t("bean.roaster") + " & " + settings.t("bean.name"))
        }
    }

    // MARK: - Origin Section

    private var originSection: some View {
        Section {
            HStack {
                Text(settings.t("bean.origin")).font(.brewBody)
                Spacer()
                TextField(settings.t("bean.originPlaceholder"), text: $bean.origin)
                    .font(.brewBody)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(.brewBrown)
            }

            Picker(settings.t("bean.process"), selection: $bean.process) {
                ForEach(ProcessType.allCases) { p in
                    Text(localizedProcess(p)).tag(p)
                }
            }
            .font(.brewBody)

            Picker(settings.t("bean.roastLevel"), selection: $bean.roastLevel) {
                ForEach(RoastLevel.allCases) { r in
                    Text(localizedRoast(r)).tag(r)
                }
            }
            .font(.brewBody)
        } header: {
            Text(settings.t("bean.origin"))
        }
    }

    // MARK: - Flavor Section

    private var flavorSection: some View {
        Section {
            TextField(settings.t("bean.flavorHint"),
                      text: $flavorText,
                      axis: .vertical)
                .font(.brewBody)
                .lineLimit(2...4)
        } header: {
            Text(settings.t("bean.flavorNotes"))
        } footer: {
            Text("Separate flavors with commas")
                .font(.brewCaption)
        }
    }

    // MARK: - Details Section

    private var detailsSection: some View {
        Section {
            HStack {
                Text(settings.t("bean.variety")).font(.brewBody)
                Spacer()
                TextField(settings.t("bean.varietyPlaceholder"), text: $bean.variety)
                    .font(.brewBody)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(.brewBrown)
            }
            HStack {
                Text(settings.t("bean.altitude")).font(.brewBody)
                Spacer()
                TextField(settings.t("bean.altitudePlaceholder"), text: $bean.altitude)
                    .font(.brewBody)
                    .multilineTextAlignment(.trailing)
                    .foregroundColor(.brewBrown)
            }
            DatePicker(settings.t("bean.roastDate"),
                       selection: Binding(
                        get: { bean.roastDate ?? Date() },
                        set: { bean.roastDate = $0 }
                       ),
                       displayedComponents: .date)
                .font(.brewBody)
        } header: {
            Text(settings.t("bean.variety") + " & Details")
        }
    }

    // MARK: - Notes Section

    private var notesSection: some View {
        Section {
            TextField(settings.t("bean.notesPlaceholder"),
                      text: $bean.notes,
                      axis: .vertical)
                .font(.brewBody)
                .lineLimit(3...6)
        } header: {
            Text(settings.t("bean.notes"))
        }
    }

    // MARK: - OCR

    private func startScan(image: UIImage) {
        isScanning    = true
        scanCompleted = false
        Task {
            let result = await BeanScanner.scan(image: image)
            await MainActor.run {
                applyResult(result)
                isScanning    = false
                scanCompleted = true
            }
            // Auto-hide badge after 2 s
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            await MainActor.run { scanCompleted = false }
        }
    }

    private func applyResult(_ result: BeanScanResult) {
        if !result.roaster.isEmpty { bean.roaster = result.roaster }
        if !result.name.isEmpty    { bean.name    = result.name    }
        if !result.origin.isEmpty  { bean.origin  = result.origin  }
        bean.process    = result.process
        bean.roastLevel = result.roastLevel
        if !result.flavorNotes.isEmpty {
            bean.flavorNotes = result.flavorNotes
            flavorText = result.flavorNotes.joined(separator: ", ")
        }
        if !result.altitude.isEmpty { bean.altitude = result.altitude }
        if !result.variety.isEmpty  { bean.variety  = result.variety  }
    }

    // MARK: - Save

    private func saveBeanAndDismiss() {
        // Parse comma-separated flavors
        bean.flavorNotes = flavorText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        beanStore.save(bean)
        dismiss()
    }

    // MARK: - Localisation helpers

    private func localizedProcess(_ p: ProcessType) -> String {
        switch p {
        case .washed:    return settings.t("bean.washed")
        case .natural:   return settings.t("bean.natural")
        case .honey:     return settings.t("bean.honey")
        case .anaerobic: return settings.t("bean.anaerobic")
        case .wetHulled: return settings.t("bean.wetHulled")
        case .other:     return settings.t("bean.other")
        }
    }

    private func localizedRoast(_ r: RoastLevel) -> String {
        switch r {
        case .light:  return settings.t("bean.light")
        case .medium: return settings.t("bean.medium")
        case .dark:   return settings.t("bean.dark")
        }
    }
}

#Preview {
    BeanEditorView()
        .environmentObject(BeanStore())
        .environmentObject(SettingsStore())
}
