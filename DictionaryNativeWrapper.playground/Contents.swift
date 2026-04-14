import Foundation

extension Dictionary {
    /// Создает нативный словарь Swift из `NSDictionary` и передает
    /// его в переданный замыкатель.
    ///
    /// Помогает, когда Objective‑C API отдает `NSDictionary`, а работать нужно
    /// уже с типизированным `[Key: Value]`. Конвертация происходит не больше
    /// одного раза за вызов.
    @inlinable
    static func withNativeDictionary<R>(
        from cocoaDictionary: NSDictionary,
        _ body: ([Key: Value]) throws -> R
    ) rethrows -> R {
        if let existing = cocoaDictionary as? [Key: Value] {
            return try body(existing)
        }
        
        var result = [Key: Value]()
        result.reserveCapacity(cocoaDictionary.count)
        
        cocoaDictionary.forEach { rawKey, rawValue in
            guard
                let key = rawKey as? Key,
                let value = rawValue as? Value
            else { return }
            
            result[key] = value
        }
        
        return try body(result)
    }
}

public extension Dictionary where Key == String, Value == Any {
    /// Универсальный helper для "нативизации" словаря вида
    /// `[AnyHashable: Any]` в `[String: Any]` без необходимости
    /// в каждом месте руками делать касты и проходы по словарю.
    ///
    @inlinable
    static func withNativeDictionary<R>(
        from dictionary: [AnyHashable: Any],
        _ body: ([String: Any]) throws -> R
    ) rethrows -> R {
        // Быстрый путь: если словарь уже нужного типа.
        if let existing = dictionary as? [String: Any] {
            return try body(existing)
        }
        
        var result = [String: Any]()
        result.reserveCapacity(dictionary.count)
        
        for (rawKey, value) in dictionary {
            guard let key = rawKey as? String else { continue }
            result[key] = value
        }
        
        return try body(result)
    }
}
