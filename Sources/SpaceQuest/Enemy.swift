// ═══════════════════════════════════════════════════════════
// Enemy.swift — ВРАГИ И СИСТЕМА БОЯ
// ═══════════════════════════════════════════════════════════
//
// 📌 КОНСТРУКЦИИ SWIFT В ЭТОМ ФАЙЛЕ:
//   • class (наследование: BossEnemy: Enemy)
//   • override (переопределение методов)
//   • convenience init (вспомогательный инициализатор)
//   • super.init (вызов родительского инициализатора)
//   • deinit (вызывается при удалении объекта)
//   • inout параметры (передача по ссылке)
//   • switch (множественное ветвление)
//   • guard let (ранний выход из Optional)
//   • continue (переход к следующей итерации цикла)
//   • Int.random(in:) (случайное число)

import Foundation

// ─── Базовый класс Enemy ─────────────────────────────────

class Enemy {
    let name: String          // константа
    var health: Int           // переменная
    let attackPower: Int

    // 📌 Computed property
    var isAlive: Bool { health > 0 }

    // 📌 Designated инициализатор (главный)
    init(name: String, health: Int, attackPower: Int) {
        self.name = name
        self.health = health
        self.attackPower = attackPower
        print("👾 Появился \(name) (❤️ \(health), ⚔️ \(attackPower))")
    }

    // 📌 Convenience инициализатор (вспомогательный)
    //   Вызывает self.init(...) — делегирует главному
    //   Удобно, когда нужны значения по умолчанию
    convenience init(name: String) {
        // 📌 Int.random(in:) — случайное число в диапазоне
        self.init(
            name: name,
            health: Int.random(in: 30...60),
            attackPower: Int.random(in: 5...15)
        )
    }

    func attack() -> Int {
        print("⚔️ \(name) атакует с силой \(attackPower)!")
        return attackPower
    }

    func takeDamage(_ amount: Int) {
        health -= amount
        print("💥 \(name) получает \(amount) урона (❤️ \(health))")
    }

    // 📌 deinit — вызывается АВТОМАТИЧЕСКИ, когда объект
    //   удаляется из памяти (ARC обнулил счётчик ссылок)
    //   В struct такого нет — только в class
    deinit {
        print("🗑️ \(name) уничтожен (память освобождена)")
    }
}

// ─── Наследование ────────────────────────────────────────

// 📌 BossEnemy наследует ВСЁ от Enemy (свойства и методы)
class BossEnemy: Enemy {

    // Новое свойство (в Enemy его нет)
    var phase = 1

    // 📌 override — переопределяем инициализатор
    //   super.init — вызываем родительский init
    init(name: String) {
        super.init(
            name: name,
            health: 100,
            attackPower: 20
        )
    }

    // 📌 override func — переопределяем метод родителя
    override func attack() -> Int {
        let bonus = phase == 2 ? 10 : 0
        let damage = attackPower + bonus
        print("👹 \(name) атакует (фаза \(phase)) с силой \(damage)!")
        return damage
    }
}

// ─── Функция боя ─────────────────────────────────────────

// 📌 inout — параметр передаётся ПО ССЫЛКЕ
//   Обычно параметры копируются (value types),
//   но inout позволяет изменять оригинал
func fight(player: inout Player, enemy: Enemy, game: Game) {
    print("\n⚔️ БОЙ! ⚔️\n")

    // while — пока оба живы
    while player.isAlive && enemy.isAlive {
        print("1️⃣ Атака    2️⃣ Защита")
        print("Выбор: ", terminator: "")

        guard let input = readLine() else {
            // 📌 EOF (конец ввода) — выходим из боя
            print("❌ Ввод прерван. Бой прекращён.")
            game.isRunning = false
            return
        }
        guard let choice = Int(input) else {
            print("❌ Неверный ввод, ход пропущен")
            continue
        }

        // switch — обязательно покрыть все case
        // default — обязателен, если не все варианты разобраны
        switch choice {
        case 1:
            let damage = Int.random(in: 10...25)
            enemy.takeDamage(damage)
        case 2:
            print("🛡️ Защита! Урон снижен вдвое.")
            let rawDamage = enemy.attack()
            player.takeDamage(rawDamage / 2)
            continue // враг уже атаковал, пропускаем его ход
        default:
            print("❌ Неверный выбор")
        }

        // Ход врага
        if enemy.isAlive {
            let damage = enemy.attack()
            player.takeDamage(damage)
        }
    }

    if player.isAlive {
        print("🎉 Победа над \(enemy.name)!")
    } else {
        print("💔 Вы погибли...")
        game.isRunning = false
    }
}
