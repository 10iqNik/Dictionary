import Foundation

final class Dictionary<Key: Hashable, Value> {
    
    // MARK: - Private properties
    
    private var array: [Bucket?]

    // MARK: - Initialization
    
    init(_ array: [Bucket] = [Bucket]()) {
        self.array = Self.initArray(array)
    }
    
    // MARK: - Public Methods
    
    subscript(key: Key) -> Value? {
        var index = Self.getIndex(for: key, in: array)
        let startIndex = index
        
        while let bucket = array[index] {
            if bucket.key == key {
                return bucket.value
            }
            index = (index + 1) & (array.count - 1)
            
            if index == startIndex { break }
        }
        
        return nil
    }
}

private extension Dictionary {
    
    static var minCapacity: Int {
        8
    }
    
    static func getIndex(
        for key: Key,
        in array: [Bucket?]
    ) -> Int {
        guard !array.isEmpty else {
            return .zero
        }
        var hasher = Hasher()
        hasher.combine(key)
        
        return abs(hasher.finalize()) & (array.count - 1)
    }
    
    static func initArray(_ array: [Bucket?]) -> [Bucket?] {
        let capacity = max(minCapacity, array.count * 2)
        var result: [Bucket?] = .init(repeating: nil, count: capacity)
        for bucket in array {
            if let key = bucket?.key {
                var index = getIndex(for: key, in: result)
                while result[index] != nil {
                    index = (index + 1) & (result.count - 1)
                }
                result[index] = bucket
            }
        }
        result.reserveCapacity(result.count)
        
        return result
    }
}

// MARK: - Bucket

extension Dictionary {
    
    struct Bucket {
        
        // MARK: - Private properties
        
        private var hash: Int
        
        // MARK: - Public properties
        
        var key: Key
        var value: Value?
        
        // MARK: - Initialization
        
        init(_ key: Key, _ value: Value?) {
            self.hash = Self.hash(key)
            self.key = key
            self.value = value
        }
        
        // MARK: - Private Methods
        
        private static func hash(_ key: Key) -> Int {
            var hasher = Hasher()
            hasher.combine(key)
                        
            return hasher.finalize()
        }
    }
}

var myDictionary = Dictionary<String, Int>([
    Dictionary.Bucket("Zero", 0),
    Dictionary.Bucket("One", 1)
])

print(myDictionary["Zero"])
print(myDictionary["One"])
print(myDictionary["Adam"])
