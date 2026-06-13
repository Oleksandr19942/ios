import Foundation

enum AmplifyBackendConfig {
    static func sendMessageStreamURL() -> URL? {
        #if APP_DEV
        let resourceName = "amplify_outputs_dev"
        #else
        let resourceName = "amplify_outputs_prod"
        #endif

        guard
            let path = Bundle.main.path(forResource: resourceName, ofType: "json"),
            let data = try? Data(contentsOf: URL(fileURLWithPath: path)),
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let custom = json["custom"] as? [String: Any],
            let urlString = custom["sendMessageStreamUrl"] as? String,
            let url = URL(string: urlString)
        else {
            return nil
        }
        return url
    }
}
