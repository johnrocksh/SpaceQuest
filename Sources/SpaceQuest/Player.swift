// ═══════════════════════════════════════════════════════════
// Player.swift — МОДЕЛЬ ИГРОКА
// ═══════════════════════════════════════════════════════════
//
// 📌 КОНСТРУКЦИИ SWIFT В ЭТОМ ФАЙЛЕ:
//   • struct (значениевый тип, стек)
//   • let — константа (неизменяемая)
//   • var — переменная (изменяемая)
//   • didSet — наблюдатель изменения свойства
//   • Computed property (isAlive, вычисляется на лету)
//   • Lazy var — ленивая инициализация
//   • init — инициализатор (конструктор)
//   • mutating func — метод, изменяющий свойства struct
//   • UUID() — уникальный идентификатор

import Foundation

// ─── struct ───────────────────────────────────────────────
// ⚡ struct = значениевый тип. Хранится в стеке (быстро).
//   При присвоении КОПИРУЕТСЯ (не ссылка).
//   Не поддерживает наследование.
//   Используется для моделей данных (Player, Point, etc.)

struct Player {

    // ─── Свойства ─────────────────────────────────────────

    // 📌 let — константа. Менять можно только в init
    let id = UUID()

    // 📌 var — переменная. Можно менять после создания

    // 📌 didSet — вызывается СРАЗУ ПОСЛЕ изменения значения
    //   Старое значение доступно через oldValue
    var name: String {
        didSet {
            print("📝 Имя изменено на \"\(name)\"")
        }
    }

    // didSet можно использовать для валидации
    var health: Int {
        didSet {
            if health < 0 { health = 0 }
            if health > maxHealth { health = maxHealth }
        }
    }

    // 📌 let — имя и тип, но значение задаётся в init
    let maxHealth: Int

    // 📌 Массив строк с значением по умолчанию
    var inventory: [String] = []

    // 📌 Computed property — не хранит значение,
    //   а вычисляет его каждый раз
    var isAlive: Bool { health > 0 }

    // 📌 Lazy var — вычисляется ТОЛЬКО ПРИ ПЕРВОМ ОБРАЩЕНИИ
    //   Полезно для "тяжёлых" или редко используемых свойств
    lazy var greeting: String = {
        return "Капитан \(name) готов к приключениям!"
    }()

    // ─── Инициализатор ────────────────────────────────────

    // 📌 init() — вызывается при создании: Player(name: "Имя")
    //   self — ссылка на текущий экземпляр
    init(name: String, health: Int = 150, maxHealth: Int = 150) {
        self.name = name
        self.health = health
        self.maxHealth = maxHealth
    }

    // ─── Mutating методы ──────────────────────────────────

    // 📌 mutating func — функция, которая МЕНЯЕТ свойства struct
    //   В class слово mutating НЕ нужно (class всегда изменяем)
    mutating func takeDamage(_ amount: Int) {
        health -= amount
        print("💥 \(name) получает \(amount) урона! (❤️ \(health))")
    }

    mutating func heal(_ amount: Int) {
        health += amount
        print("💚 +\(amount) здоровья! (❤️ \(health))")
    }
}
