# 💎 LiquidGlass UI Library

\<p align="center">
&#x20; \<strong>A Modern, Lightweight & Animated UI Library for Roblox\</strong>
\</p>

\<p align="center">
&#x20; Built with Luau · Glassmorphism Design · Smooth Animations · Multi-language Support
\</p>

---

## ✨ Overview

**LiquidGlass UI Library** is a modern Roblox UI framework designed to provide developers with a clean, elegant, and interactive interface.

Inspired by the Glassmorphism design concept, LiquidGlass combines translucent surfaces, subtle gradients, animated borders, smooth transitions, and a minimal dark aesthetic to create a premium user experience.

The library provides an easy-to-use API for building customizable interfaces without manually creating every UI element.

Whether you're developing a utility interface, an interactive control panel, or a personal Roblox project, LiquidGlass offers a flexible foundation for your UI.

## 🚀 Features

| Feature                | Description                                                     |
| ---------------------- | --------------------------------------------------------------- |
| 💎 Glassmorphism UI    | Translucent surfaces, gradients and elegant borders.            |
| 🎨 Premium Design      | Modern dark interface with champagne-gold accents.              |
| ⚡ Smooth Animations    | Tween-based transitions, hover effects and ripple interactions. |
| 📱 Responsive Scaling  | Automatically adjusts UI scale based on viewport dimensions.    |
| 🖱️ Draggable Window   | Freely move the interface across the screen.                    |
| 🔍 Search System       | Quickly filter available controls.                              |
| 🌍 Multi-language      | 15 built-in languages with custom translation support.          |
| 🔔 Notification System | Animated toast notifications with progress indicators.          |
| 📑 Tab Navigation      | Organize controls into separate categories.                     |
| 🔘 Toggle              | Interactive boolean controls.                                   |
| 🎚️ Slider             | Adjustable integer values within a specified range.             |
| 📂 Dropdown            | Select an option from a predefined list.                        |
| ⌨️ Keyboard Shortcut   | Toggle the interface using a configurable key.                  |
| 🧹 Cleanup Support     | Destroy the window and release associated resources.            |

## 📦 Installation

1. Create a `ModuleScript` inside Roblox Studio.
2. Paste the LiquidGlass source code into the ModuleScript.
3. Place the ModuleScript somewhere accessible to your LocalScript.
4. Require the library and initialize your window.

## ⚙️ Quick Start

```lua
local Library = require(game.ReplicatedStorage.LiquidGlass)

local Window = Library.new(
    "My Premium Interface",
    Enum.KeyCode.RightShift,
    2
)

local MainTab = Window:Tab("Main")

MainTab:Button("Click Me", function()
    Window:Notify("Button clicked!", 3)
end)

MainTab:Toggle("Enable Feature", false, function(state)
    print("Toggle:", state)
end)

MainTab:Slider("WalkSpeed", 16, 100, 16, function(value)
    print("WalkSpeed:", value)
end)

MainTab:Dropdown("Select Mode", {
    "Normal",
    "Fast",
    "Extreme"
}, function(option)
    print("Selected:", option)
end)
```

## 📚 API Documentation

### 1. Create Window

```lua
local Window = Library.new(title, toggleKey, loadSeconds)
```

| Parameter     | Type          | Description                                  |
| ------------- | ------------- | -------------------------------------------- |
| `title`       | string        | Window title.                                |
| `toggleKey`   | Enum.KeyCode? | Keyboard shortcut. Defaults to `RightShift`. |
| `loadSeconds` | number?       | Loading animation duration. Defaults to `2`. |

Returns a window object containing the library methods.

### 2. Create Tab

```lua
local Tab = Window:Tab("Main")
```

Creates a new navigation tab and returns an object for adding controls.

### 3. Button

```lua
Tab:Button("Execute", function()
    print("Executed!")
end)
```

Creates an interactive button that executes its callback when activated.

### 4. Toggle

```lua
Tab:Toggle("Enable Feature", false, function(state)
    print(state)
end)
```

| Parameter  | Type     | Description                         |
| ---------- | -------- | ----------------------------------- |
| `text`     | string   | Toggle label.                       |
| `default`  | boolean  | Initial state.                      |
| `callback` | function | Receives the updated boolean state. |

### 5. Slider

```lua
Tab:Slider("Field of View", 50, 120, 70, function(value)
    print(value)
end)
```

| Parameter  | Type     | Description                         |
| ---------- | -------- | ----------------------------------- |
| `text`     | string   | Slider label.                       |
| `min`      | number   | Minimum value.                      |
| `max`      | number   | Maximum value.                      |
| `default`  | number   | Initial value.                      |
| `callback` | function | Receives the updated integer value. |

**Note:** Slider values are rounded to integers.

### 6. Dropdown

```lua
Tab:Dropdown("Select Language", {
    "English",
    "Vietnamese",
    "Japanese"
}, function(option)
    print(option)
end)
```

Creates an expandable selection menu.

The callback returns the selected option as a string.

### 7. Notifications

```lua
Window:Notify("Configuration saved!", 3)
```

Displays an animated notification with a countdown progress indicator.

### 8. Language System

LiquidGlass includes 15 built-in languages:

- Vietnamese
- English
- Chinese
- Japanese
- Korean
- Thai
- Indonesian
- Spanish
- French
- German
- Portuguese
- Russian
- Arabic
- Hindi
- Italian
- Turkish

**Change language:**

```lua
Window:SetLanguage("en")
```

**Add custom translations:**

```lua
Window:AddTranslations("en", {
    ["Tìm kiếm"] = "Search",
    ["Cài đặt"] = "Settings"
})
```

Supported language codes can be found in the library's `LANGUAGES` definition.

### 9. Window Visibility

The interface can be hidden or displayed using:

- The floating menu button.
- The configured keyboard shortcut.
- `RightShift` by default.

### 10. Destroy Window

```lua
Window:Destroy()
```

Destroys the interface, removes its blur effect, and disconnects the library's tracked connections.

## 🎨 Design & User Experience

LiquidGlass focuses on a consistent visual experience:

- Dark translucent backgrounds.
- Champagne-gold accent colors.
- Rounded glass-style components.
- Animated gradient borders.
- Smooth hover and click feedback.
- Ripple interaction effects.
- Animated tab transitions.
- Dynamic loading progress.
- Background blur effects.

## 🛠️ Technical Information

| Property       | Details                   |
| -------------- | ------------------------- |
| Framework      | Roblox                    |
| Language       | Luau                      |
| UI System      | Roblox Instance-based GUI |
| Animation      | TweenService              |
| Input Handling | UserInputService          |
| Visual Effects | Lighting / BlurEffect     |
| Typography     | Gotham                    |
| Architecture   | ModuleScript              |
| Execution      | Client-side               |

## 📋 Requirements

- Roblox environment.
- Luau support.
- A LocalScript to initialize the interface.
- A ModuleScript containing the library.

The library uses Roblox services including `Players`, `UserInputService`, `TweenService`, and `Lighting`.

## ⚠️ Notes & Limitations

- Designed for client-side interface creation.
- The interface is parented to the local player's `PlayerGui`.
- The library uses a shared `LiquidGlassBlur` effect in `Lighting`.
- Slider values are integer-based.
- Dropdown options are provided when the dropdown is created.
- The library currently provides Button, Toggle, Slider and Dropdown controls.
- Custom themes and additional control types are not currently exposed through the public API.

## 📄 License

Add your preferred open-source license before publishing this project.

---

\<p align="center">   \<strong>LiquidGlass UI Library\</strong>   \<br>   Designed for developers who value clean interfaces and smooth interactions.   \<br>\<br>   Made with 💎 and Luau. \</p>
