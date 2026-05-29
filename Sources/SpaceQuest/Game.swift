// ═══════════════════════════════════════════════════════════
// Game.swift — ИГРОВОЙ ДВИЖОК
// ═══════════════════════════════════════════════════════════
//
// 📌 КОНСТРУКЦИИ SWIFT В ЭТОМ ФАЙЛЕ:
//   • class (ссылочный тип, хип)
//   • var / let (изменяемые / неизменяемые переменные)
//   • Dictionary [String: Bool] (словарь)
//   • Computed property (вычисляемое свойство)
//   • allSatisfy — метод с closure
//   • Array<функций> — функции как значения
//   • if let — безопасное извлечение Optional
//   • while — цикл с условием
//   • guard let — ранний выход
//   • Интерполяция строк \(variable)
//   • trimingCharacters — работа со строками

import Foundation

// ─── class ────────────────────────────────────────────────
// ⚡ class = ссылочный тип. Объект лежит в куче (heap),
//   при присвоении копируется ссылка, а не сам объект.
//   Поддерживает наследование и deinit.
//
//   ╔═══════════════╦══════════════════╦══════════════════╗
//   ║               ║ struct           ║ class            ║
//   ╠═══════════════╬══════════════════╬══════════════════╣
//   ║ Тип           ║ value (значение) ║ reference (ссылка)║
//   ║ Память        ║ стек            ║ куча (heap)      ║
//   ║ Наследование  ║ нет             ║ да               ║
//   ║ deinit        ║ нет             ║ да               ║
//   ╚═══════════════╩══════════════════╩══════════════════╝

class Game {

    // ─── Свойства ─────────────────────────────────────────

    // var — можно менять после создания
    var player = Player(name: "Капитан")
    var isRunning = true
    var levelIndex = 0

    // 📌 Dictionary (словарь) — [Ключ: Значение]
    //   Ключ — String, значение — Bool
    var foundParts: [String: Bool] = [
        "топливный_насос": false,
        "термостат":       false,
        "катушка":         false,
        "процессор":       false,
        "уплотнитель":     false
    ]

    // 📌 Computed property — не хранит значение,
    //   а вычисляет его каждый раз при обращении
    var allPartsFound: Bool {
        // allSatisfy — проверяет, ВСЕ ли элементы
        // соответствуют условию (closure внутри)
        foundParts.values.allSatisfy { $0 == true }
    }

    // ─── Методы ───────────────────────────────────────────

    func start() {
        printIntro()
        readPlayerName()

        // 📌 Массив функций — каждая имеет тип (Game) -> Void
        //   Функции — "граждане первого класса" в Swift,
        //   их можно хранить в массивах и передавать
        let levels: [(Game) -> Void] = [
            levelCrash,
            levelForest,
            levelFactory,
            levelBoss,
            levelFinal
        ]

        // while — выполняется, пока условие true
        while isRunning && levelIndex < levels.count {
            printStats()
            // Вызываем функцию текущего уровня,
            // передавая self (ссылку на этот объект)
            levels[levelIndex](self)
            levelIndex += 1

            // Лечение между уровнями (чтобы игра была проходимой)
            if levelIndex < levels.count && player.isAlive {
                player.heal(30)
            }
        }

        if allPartsFound {
            printWin()
        }

        print("\nИгра окончена. Спасибо, \(player.name)!")
    }

    // private — метод доступен только внутри этого класса
    private func printIntro() {
        print("""
        
        ╔══════════════════════════════════╗
        ║     SPACE QUEST: КРУШЕНИЕ        ║
        ║     Космическое приключение      ║
        ╚══════════════════════════════════╝
        
        Вы — капитан космического корабля "Комета".
        Корабль терпит крушение на неизвестной планете.
        Двигатель повреждён — нужно найти 5 деталей!
        
        """)
    }

    private func readPlayerName() {
        print("Введите имя капитана: ", terminator: "")
        // 📌 if let — безопасно извлекаем Optional
        //   readLine() возвращает String? (может быть nil)
        if let name = readLine(),
           // 📌 trimingCharacters — удаляет пробелы
           !name.trimmingCharacters(in: .whitespaces).isEmpty {
            player.name = name
        }
        print("\nДобро пожаловать, капитан \(player.name)! 🚀\n")
    }

    private func printStats() {
        // 📌 Интерполяция строк: \(имя_переменной)
        print("""
        ─────────────────────────────────
         \(player.name)  |  ❤️ \(player.health)/\(player.maxHealth)
         🎒 \(player.inventory.isEmpty ? "пусто" : player.inventory.joined(separator: ", "))
        ─────────────────────────────────
        """)
    }

    // public (по умолчанию) — доступен из других файлов
    func findPart(_ name: String) {
        foundParts[name] = true
        player.inventory.append(name)
        print("🔧 Найдена деталь: \(name)!")
    }

    private func printWin() {
        print("""
        
        🎉🎉🎉  ПОБЕДА!  🎉🎉🎉
        
        Все детали собраны! Двигатель запущен!
        Корабль "Комета" взлетает и берёт курс домой.
        
        Спасибо за приключение, \(player.name)!
        
        """)
    }
}
