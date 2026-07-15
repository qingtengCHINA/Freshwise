import PhotosUI
import SwiftData
import SwiftUI
import UIKit

struct EditFoodView: View {
    let food: FoodItem

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var name: String
    @State private var category: FoodCategory
    @State private var quantityText: String
    @State private var unit: FoodUnit
    @State private var purchaseDate: Date
    @State private var isOpened: Bool
    @State private var openedDate: Date
    @State private var expirationDate: Date
    @State private var storageLocation: StorageLocation
    @State private var reminderEnabled: Bool
    @State private var nutritionText: String
    @State private var notes: String
    @State private var imageData: Data?
    @State private var errorMessage: String?

    init(food: FoodItem) {
        self.food = food
        _name = State(initialValue: food.name)
        _category = State(initialValue: food.category)
        _quantityText = State(initialValue: food.quantity.rounded() == food.quantity ? String(Int(food.quantity)) : String(food.quantity))
        _unit = State(initialValue: food.unit)
        _purchaseDate = State(initialValue: food.purchaseDate)
        _isOpened = State(initialValue: food.isOpened)
        _openedDate = State(initialValue: food.openedDate ?? .now)
        _expirationDate = State(initialValue: food.expirationDate)
        _storageLocation = State(initialValue: food.storageLocation)
        _reminderEnabled = State(initialValue: food.reminderEnabled)
        _nutritionText = State(initialValue: food.nutritionText)
        _notes = State(initialValue: food.notes)
        _imageData = State(initialValue: food.imageData)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    imagePicker

                    if let errorMessage {
                        Text(errorMessage)
                            .font(AppTypography.footnoteEmphasized)
                            .foregroundStyle(AppTheme.red)
                            .padding(10)
                            .background(AppTheme.redSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }

                    mainFields
                    dateFields
                    textFields
                }
                .padding(16)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationTitle(AppLocalizer.string("编辑食品"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(AppLocalizer.string("取消")) { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(AppLocalizer.string("保存")) {
                        save()
                    }
                    .fontWeight(.bold)
                    .disabled(!canSave)
                }
            }
        }
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && expirationDate >= purchaseDate
    }

    private var imagePicker: some View {
        let selection = Binding<PhotosPickerItem?>(
            get: { selectedPhoto },
            set: { item in
                selectedPhoto = item
                Task { await handlePhotoSelection(item) }
            }
        )

        return PhotosPicker(selection: selection, matching: .images, photoLibrary: .shared()) {
            ZStack {
                if let imageData, let image = UIImage(data: imageData) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    AppTheme.surfaceHigh
                    VStack(spacing: 8) {
                        Image(systemName: category.iconName)
                            .font(.system(size: 44, weight: .semibold))
                        Text(AppLocalizer.string("更换图片"))
                            .font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundStyle(AppTheme.primary)
                }
            }
            .frame(height: 190)
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
            }
        }
        .buttonStyle(InteractiveCardStyle())
    }

    private func handlePhotoSelection(_ item: PhotosPickerItem?) async {
        guard let item else { return }

        do {
            let data = try await item.loadTransferable(type: Data.self)
            imageData = data.map { ImageDataProcessor.normalizedJPEGData(from: $0) }
        } catch {
            errorMessage = AppLocalizer.string("图片读取失败，请重新选择。")
        }
    }

    private var mainFields: some View {
        groupedCard {
            row("名称") {
                TextField(AppLocalizer.string("食品名称"), text: $name)
                    .multilineTextAlignment(.trailing)
            }
            Divider()
            pickerRow("分类", selection: $category, values: FoodCategory.allCases) { $0.rawValue }
            Divider()
            HStack {
                Text(AppLocalizer.string("数量"))
                    .foregroundStyle(AppTheme.secondaryText)
                Spacer()
                TextField("1", text: $quantityText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 88)
                Picker(AppLocalizer.string("单位"), selection: $unit) {
                    ForEach(FoodUnit.allCases) { unit in
                        Text(AppLocalizer.string(unit.rawValue)).tag(unit)
                    }
                }
                .pickerStyle(.menu)
            }
            .padding(.vertical, 13)
            Divider()
            pickerRow("存放位置", selection: $storageLocation, values: StorageLocation.allCases) { $0.rawValue }
        }
    }

    private var dateFields: some View {
        groupedCard {
            DatePicker(AppLocalizer.string("购买日期"), selection: $purchaseDate, displayedComponents: .date)
                .padding(.vertical, 13)
            Divider()
            Toggle(AppLocalizer.string("已开封"), isOn: $isOpened)
                .padding(.vertical, 13)
            if isOpened {
                Divider()
                DatePicker(AppLocalizer.string("开封日期"), selection: $openedDate, displayedComponents: .date)
                    .padding(.vertical, 13)
            }
            Divider()
            DatePicker(AppLocalizer.string("保质期"), selection: $expirationDate, displayedComponents: .date)
                .padding(.vertical, 13)
            Divider()
            Toggle(AppLocalizer.string("到期提醒"), isOn: $reminderEnabled)
                .padding(.vertical, 13)
        }
    }

    private var textFields: some View {
        groupedCard {
            VStack(alignment: .leading, spacing: 8) {
                Text(AppLocalizer.string("营养成分表"))
                    .foregroundStyle(AppTheme.secondaryText)
                TextEditor(text: $nutritionText)
                    .frame(minHeight: 82)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.vertical, 13)
            Divider()
            VStack(alignment: .leading, spacing: 8) {
                Text(AppLocalizer.string("备注"))
                    .foregroundStyle(AppTheme.secondaryText)
                TextEditor(text: $notes)
                    .frame(minHeight: 82)
                    .scrollContentBackground(.hidden)
                    .padding(8)
                    .background(AppTheme.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
            .padding(.vertical, 13)
        }
    }

    private func save() {
        guard canSave else {
            errorMessage = AppLocalizer.string("请填写名称，并确认保质期晚于购买日期。")
            return
        }

        food.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        food.category = category
        food.quantity = Double(quantityText.replacingOccurrences(of: ",", with: ".")) ?? 1
        food.unit = unit
        food.purchaseDate = purchaseDate
        food.isOpened = isOpened
        food.openedDate = isOpened ? openedDate : nil
        food.expirationDate = expirationDate
        food.storageLocation = storageLocation
        food.reminderEnabled = reminderEnabled
        food.nutritionText = nutritionText
        food.notes = notes
        food.imageData = imageData
        food.updatedAt = .now

        do {
            try modelContext.save()
            let payload = FoodNotificationPayload(food: food)
            Task { await NotificationScheduler.shared.rescheduleNotifications(for: payload) }
            dismiss()
        } catch {
            errorMessage = "\(AppLocalizer.string("保存失败"))：\(error.localizedDescription)"
        }
    }

    private func groupedCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .font(AppTypography.body)
        .padding(.horizontal, 12)
        .background(AppTheme.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(AppTheme.outline.opacity(0.55), lineWidth: 1)
        }
    }

    private func row<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(AppLocalizer.string(title))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            content()
        }
        .padding(.vertical, 13)
    }

    private func pickerRow<Value: Hashable & Identifiable>(
        _ title: String,
        selection: Binding<Value>,
        values: [Value],
        label: @escaping (Value) -> String
    ) -> some View {
        HStack {
            Text(AppLocalizer.string(title))
                .foregroundStyle(AppTheme.secondaryText)
            Spacer()
            Picker(AppLocalizer.string(title), selection: selection) {
                ForEach(values) { value in
                    Text(AppLocalizer.string(label(value))).tag(value)
                }
            }
            .pickerStyle(.menu)
            .tint(AppTheme.primary)
        }
        .padding(.vertical, 13)
    }
}
