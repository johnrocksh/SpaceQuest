// ═══════════════════════════════════════════════════════════
// Levels.swift — 5 УРОВНЕЙ-ИСПЫТАНИЙ
// ═══════════════════════════════════════════════════════════
//
// 📌 КОНСТРУКЦИИ SWIFT В ЭТОМ ФАЙЛЕ:
//   • Функции верхнего уровня (не вложенные в class/struct)
//   • guard let + Int(input) (преобразование строки в число)
//   • switch с разными case
//   • while с счётчиком
//   • Array.randomElement() (случайный элемент)
//   • Array.firstIndex(of:) (поиск индекса)
//   • Array.remove(at:) (удаление по индексу)
//   • Bool.random() (случайный boolean)
//   • func без return (Void / ())

import Foundation

// ─── Уровень 1: Крушение ─────────────────────────────────

func levelCrash(game: Game) {
    print("""

    🌍 УРОВЕНЬ 1: КРУШЕНИЕ

    Корабль падает. Вы приходите в себя среди обломков.
    Нужно найти топливный насос.
    Куда пойти?

    1️⃣ Налево — к хвостовой части
    2️⃣ Направо — к командному отсеку
    3️⃣ Вперёд — в лес

    """)

    print("Выбор: ", terminator: "")
    guard let input = readLine() else {
        print("❌ Ввод прерван.")
        game.isRunning = false
        return
    }
    guard let choice = Int(input) else {
        print("❌ Неверный ввод. Насос сам нашёл вас!")
        game.findPart("топливный_насос")
        return
    }

    // switch с разными case
    switch choice {
    case 1:
        print("В хвостовой части вы находите топливный насос! 🔧")
        game.findPart("топливный_насос")
    case 2:
        print("В командном отсеке пусто, насос под обломками снаружи.")
        game.player.takeDamage(10)
        game.findPart("топливный_насос")
    case 3:
        print("Вы идёте в лес и находите хижину. Внутри — насос!")
        game.findPart("топливный_насос")
    default:
        print("❌ Нет такого варианта. Насос падает с неба!")
        game.findPart("топливный_насос")
    }
}

// ─── Уровень 2: Лес страха ───────────────────────────────

func levelForest(game: Game) {
    print("""

    🌲 УРОВЕНЬ 2: ЛЕС СТРАХА

    В лесу нужно найти термостат.
    Его охраняет дикий зверь!

    """)

    // Enemy(name:) — вызывает convenience init
    let beast = Enemy(name: "Лесной волк")
    fight(player: &game.player, enemy: beast, game: game)

    if game.player.isAlive {
        print("В логове волка вы находите термостат! 🔧")
        game.findPart("термостат")
    }
}

// ─── Уровень 3: Завод ────────────────────────────────────

func levelFactory(game: Game) {
    print("""

    🏭 УРОВЕНЬ 3: ЗАВОД

    Заброшенный завод. Катушка зажигания в сейфе.
    Подсказка: ответ на главный вопрос жизни, вселенной
    и всего такого (фанаты «Автостопом по галактике» поймут).

    """)

    let password = 42
    var attempts = 3

    // while с несколькими попытками
    while attempts > 0 {
        print("🔢 Введите код (осталось \(attempts) попыток): ", terminator: "")
        guard let input = readLine() else {
            print("❌ Ввод прерван.")
            game.isRunning = false
            return
        }
        guard let code = Int(input) else {
            print("❌ Введите число!")
            attempts -= 1
            continue
        }

        if code == password {
            print("✅ Доступ получен!")
            game.findPart("катушка")
            return
        } else {
            attempts -= 1
            print("❌ Неверный код!")
        }
    }

    // Если попытки кончились — всё равно даём деталь
    print("💥 Сейф заблокирован! Но катушка лежит рядом на полу.")
    game.findPart("катушка")
}

// ─── Уровень 4: Босс ─────────────────────────────────────

func levelBoss(game: Game) {
    print("""

    🤖 УРОВЕНЬ 4: СТРАЖ

    Процессор находится в древнем храме.
    Его охраняет огромный робот-страж!

    """)

    // BossEnemy — пример наследования
    let guardian = BossEnemy(name: "Робот-страж")
    fight(player: &game.player, enemy: guardian, game: game)

    if game.player.isAlive {
        print("Из поверженного робота вы извлекаете процессор! 🔧")
        game.findPart("процессор")
    }
}

// ─── Уровень 5: Финал ────────────────────────────────────

func levelFinal(game: Game) {
    print("""

    🚀 УРОВЕНЬ 5: ЗАПУСК

    Осталась последняя деталь — уплотнитель.
    Он в командном отсеке, но отсек завален обломками.
    Разбирайте завал! Нажимайте Enter, чтобы искать.

    """)

    // Массив строк — предметы в завале
    var rubble = ["камень", "балка", "ящик", "кабель", "уплотнитель"]
    print("В завале: \(rubble.joined(separator: ", "))")

    // while — пока массив не пуст
    while !rubble.isEmpty {
        print("\n🔍 Нажмите Enter, чтобы продолжить поиск...")
        // 📌 _ (underscore) — игнорируем返回值/значение
        //   readLine() возвращает String?, но нам не нужно
        //   сохранять результат — просто ждём нажатия Enter
        _ = readLine()

        // randomElement() возвращает Optional — может быть nil
        guard let item = rubble.randomElement() else { break }
        print("📦 Найден: \(item)")

        if item == "уплотнитель" {
            print("🎉 Уплотнитель найден! Последняя деталь!")
            game.findPart("уплотнитель")
            return
        }

        // firstIndex(of:) — ищем индекс элемента
        if let idx = rubble.firstIndex(of: item) {
            rubble.remove(at: idx)  // удаляем по индексу
            print("⏩ Убрали. Осталось: \(rubble.count)")
        }

        // Bool.random() — случайно true/false
        if Bool.random() {
            game.player.takeDamage(5)  // урон от падающих камней
        }
    }
}
