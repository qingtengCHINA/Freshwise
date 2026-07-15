import Foundation

enum FoodRecognitionPrompt {
    static func make() -> String {
        let allowedCategories = FoodCategory.allCases.map(\.rawValue).joined(separator: "、")
        let allowedLocations = StorageLocation.allCases.map(\.rawValue).joined(separator: "、")
        let allowedUnits = FoodUnit.allCases.map(\.rawValue).joined(separator: "、")

        return """
        请识别图片中的食品、包装文字、日期、营养成分表和储存线索。
        你必须只返回一个 JSON 对象，不要 Markdown，不要解释，不要代码块。
        JSON 字段必须包含：
        {
          "名称": "食品名称，无法识别时写未命名食品",
          "分类": "\(allowedCategories)" 之一,
          "数量": 数字，没有明确数量时写 1,
          "单位": "\(allowedUnits)" 之一,
          "存放位置": "\(allowedLocations)" 之一,
          "营养成分表": "识别到的营养成分表文字，没有则空字符串",
          "保质期": 从添加当天开始计算的建议保鲜天数，必须是纯数字,
          "包装文字": "识别到的包装和日期文字，没有则空字符串",
          "备注": "储存条件、开封状态或不确定性说明",
          "AI建议": "一句面向用户的保鲜建议"
        }
        分类和存放位置不允许输出列表外的值；无法判断时分别输出"其他"。
        """
    }
}
