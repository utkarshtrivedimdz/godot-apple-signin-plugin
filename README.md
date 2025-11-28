# Godot Apple Sign-In Plugin

A SwiftGodot plugin that enables Apple Sign-In authentication for Godot Engine 4.x iOS games.

## Features

- Native Apple Sign-In using AuthenticationServices framework
- Returns identity token (JWT) for backend authentication
- Supports email and full name scope requests
- Credential state checking for session validation

## Requirements

- Godot Engine 4.2+
- Xcode 15+
- iOS 13.0+
- Swift 5.9+
- SwiftGodot

## Installation

### 1. Build the Plugin

```bash
cd Swift
swift build -c release
```

For iOS:
```bash
./build.sh release ios
```

### 2. Copy to Godot Project

Copy the built frameworks and gdextension to your Godot project:

```
your-godot-project/
└── addons/
    └── iosplugins/
        ├── applesignin.gdextension
        └── ios/
            ├── AppleSignIn.framework/
            └── SwiftGodot.framework/
```

### 3. Configure Xcode Project

1. Add "Sign In with Apple" capability in Xcode
2. Ensure your provisioning profile includes the capability
3. Add to your entitlements:
```xml
<key>com.apple.developer.applesignin</key>
<array>
    <string>Default</string>
</array>
```

### 4. Configure Godot Export

In `export_presets.cfg`, add:
```ini
entitlements/additional="<key>com.apple.developer.applesignin</key><array><string>Default</string></array>"
```

## Usage

### GDScript Example

```gdscript
var apple_plugin = null

func _ready():
    if ClassDB.class_exists("AppleSignIn"):
        apple_plugin = ClassDB.instantiate("AppleSignIn")
        apple_plugin.sign_in_success.connect(_on_apple_sign_in_success)
        apple_plugin.sign_in_failed.connect(_on_apple_sign_in_failed)
        apple_plugin.sign_in_cancelled.connect(_on_apple_sign_in_cancelled)

func start_apple_sign_in():
    if apple_plugin and apple_plugin.isAvailable():
        apple_plugin.signIn()

func _on_apple_sign_in_success(identity_token: String, authorization_code: String,
                                user_identifier: String, email: String, full_name: String):
    print("Apple Sign-In successful!")
    print("Identity Token: ", identity_token)
    # Send identity_token to your backend for authentication

func _on_apple_sign_in_failed(error_code: int, message: String):
    print("Apple Sign-In failed: ", message)

func _on_apple_sign_in_cancelled():
    print("Apple Sign-In cancelled by user")
```

## API Reference

### Methods

| Method | Description |
|--------|-------------|
| `isAvailable() -> Bool` | Check if Apple Sign-In is available on the device |
| `signIn()` | Start Apple Sign-In flow with email and full name scopes |
| `signInWithScopes(requestEmail: Bool, requestFullName: Bool)` | Start sign-in with custom scopes |
| `checkCredentialState(userIdentifier: String)` | Check if credentials are still valid |

### Signals

| Signal | Parameters | Description |
|--------|------------|-------------|
| `sign_in_success` | identity_token, authorization_code, user_identifier, email, full_name | Emitted on successful authentication |
| `sign_in_failed` | error_code, message | Emitted when authentication fails |
| `sign_in_cancelled` | - | Emitted when user cancels |
| `credential_state_checked` | user_identifier, is_authorized | Emitted after credential state check |

## Backend Integration

The `identity_token` returned is a JWT that can be validated server-side. For Nakama, configure:

```yaml
social:
  apple:
    bundle_id: "com.your.app.bundleid"
```

Then authenticate:
```gdscript
var session = await client.authenticate_apple_async(identity_token)
```

## License

MIT License
