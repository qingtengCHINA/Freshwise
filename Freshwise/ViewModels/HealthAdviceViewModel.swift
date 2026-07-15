import Foundation

struct HealthAdviceViewModel {
    let items: [HealthAdvice] = [
        HealthAdvice(
            id: "expiry-triage",
            title: "临期食品三步处理",
            subtitle: "像整理健康指标一样，把到期风险分层处理。",
            category: "食品安全",
            iconName: "calendar.badge.exclamationmark",
            tone: .orange,
            highlights: [
                "先看已过期和今天到期，再处理还剩 1-3 天的食品。",
                "日期只是风险提示，最终还要结合外观、气味、包装和储存温度。"
            ],
            actions: [
                "把今天到期食品移到冷藏室最显眼位置。",
                "临期但暂时吃不完的食材优先分装冷冻。",
                "已经变味、发黏、鼓包或霉变的食品直接丢弃。"
            ],
            safetyNote: "老人、孕妇、儿童和免疫力较弱人群应更保守处理临期或剩菜食品。"
        ),
        HealthAdvice(
            id: "fridge-zones",
            title: "冷藏区分层存放",
            subtitle: "减少交叉污染，让食材在正确位置保鲜。",
            category: "保鲜习惯",
            iconName: "refrigerator.fill",
            tone: .blue,
            highlights: [
                "熟食和即食食品放上层，生肉、水产放下层密封盒。",
                "冷藏室不要塞满，留出空气流通空间。"
            ],
            actions: [
                "生肉下方加托盘，避免汁液滴到其他食品。",
                "开封食品写上开封日期，按开封后期限管理。",
                "冰箱门适合调味品，不适合牛奶和易变质食品。"
            ],
            safetyNote: "冷藏不能杀菌，只能减缓微生物增长；异常气味和外观仍应优先处理。"
        ),
        HealthAdvice(
            id: "nutrition-label",
            title: "看懂营养成分表",
            subtitle: "购物和清库存时，快速关注能量、钠、糖和脂肪。",
            category: "营养选择",
            iconName: "list.clipboard.fill",
            tone: .green,
            highlights: [
                "优先看每 100 克或每份的能量、蛋白质、脂肪、碳水和钠。",
                "同类食品比较时，用同一单位比较更可靠。"
            ],
            actions: [
                "高钠零食和调味食品不要连续大量食用。",
                "饮料优先关注糖含量和每瓶实际摄入量。",
                "把高能量临期食品安排到运动日或多人分享。"
            ],
            safetyNote: "营养建议只用于日常饮食管理；慢病、过敏或特殊饮食需求应遵循医生建议。"
        ),
        HealthAdvice(
            id: "leftover-reheat",
            title: "剩菜安全复热",
            subtitle: "剩菜不是只看日期，复热和保存方式同样关键。",
            category: "食品安全",
            iconName: "flame.fill",
            tone: .red,
            highlights: [
                "剩菜应尽快降温后冷藏，避免长时间室温放置。",
                "复热要充分加热到中心也变热，不建议反复加热多次。"
            ],
            actions: [
                "大份剩菜分成小盒冷藏，降温更快。",
                "汤、卤味和肉类复热时搅拌或翻面，让热量更均匀。",
                "吃不完的剩菜不要再次混回原盒。"
            ],
            safetyNote: "出现酸味、霉点、拉丝、发黏或异常气泡时，不要通过加热继续食用。"
        ),
        HealthAdvice(
            id: "freezer-batching",
            title: "冷冻分装减少浪费",
            subtitle: "把吃不完变成可计划库存，而不是忘在冰箱深处。",
            category: "减少浪费",
            iconName: "snowflake",
            tone: .purple,
            highlights: [
                "冷冻前按一次食用量分装，并标注名称和日期。",
                "冷冻延长保鲜，但风味和口感仍会随时间下降。"
            ],
            actions: [
                "生肉、面包、熟食按份冷冻，避免整袋反复解冻。",
                "每周清点一次冷冻室，把较早冷冻的食品排到前面。",
                "解冻后尽量一次吃完，不要反复冷冻。"
            ],
            safetyNote: "停电、化冻或包装破损会增加风险；不确定时按更保守方式处理。"
        )
    ]

    var featuredItem: HealthAdvice {
        items[0]
    }
}
