# 💎 LiquidGlass UI Library

**A modern glassmorphism UI framework for Roblox, built with Luau.**

LiquidGlass is a lightweight and customizable Roblox UI library focused on elegant visuals, smooth animations, and a clean developer experience. It combines a translucent glass interface with practical controls and built-in multilingual support.

<p align="center">

**Glassmorphism · Smooth Animations · Responsive Layout · Multilingual Support**

</p>

---

## ✨ Features

| Feature | Description |
|---|---|
| Glassmorphism Design | Translucent surfaces with refined glass-style borders. |
| Animated Interface | Smooth transitions, hover effects, and interactive feedback. |
| Responsive Scaling | Automatically adjusts to the player's viewport. |
| Loading Screen | Built-in animated loading progress indicator. |
| Search System | Search for controls inside the interface. |
| Language Selector | Switch between supported interface languages. |
| Notification System | Display animated in-game notifications. |
| Draggable Window | Move the interface using its title bar. |
| Visibility Controls | Hide or show the interface with a keyboard shortcut or floating button. |
| Dynamic Components | Create tabs and interactive UI controls through a simple API. |

## 🎨 Design

LiquidGlass uses a dark translucent interface with champagne-gold accents, animated gradient borders, subtle highlights, and background blur.

The layout is designed to keep the interface visually clean while maintaining convenient access to controls.

## 📦 Installation

1. Create a **ModuleScript** inside `ReplicatedStorage`.
2. Rename the ModuleScript to `LiquidGlass`.
3. Paste the LiquidGlass source code into the ModuleScript.
4. Create a **LocalScript** inside `StarterPlayerScripts`.
5. Require the library from your LocalScript.

## 🚀 Quick Start

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LiquidGlass = require(ReplicatedStorage:WaitForChild("LiquidGlass"))

local Window = LiquidGlass.new(
    "My First UI",
    Enum.KeyCode.RightShift,
    2
)

local MainTab = Window:Tab("Main")

MainTab:Button("Click Me", function()
    Window:Notify("Button clicked!", 3)
end)

MainTab:Toggle("Enable Feature", false, function(value)
    print("Toggle state:", value)
end)

MainTab:Slider("WalkSpeed", 0, 100, 16, function(value)
    print("Selected value:", value)
end)

MainTab:Dropdown("Select Option", {
    "Option 1",
    "Option 2",
    "Option 3"
}, function(value)
    print("Selected:", value)
end)
```

## 📚 API Documentation

### 1. Create a Window

```lua
local Window = LiquidGlass.new(title, toggleKey, loadSeconds)
```

| Parameter | Type | Description |
|---|---|---|
| `title` | `string` | Window and loading screen title. |
| `toggleKey` | `Enum.KeyCode?` | Keyboard shortcut for showing or hiding the UI. Defaults to `RightShift`. |
| `loadSeconds` | `number?` | Loading screen duration in seconds. Defaults to `2`. |

### 2. Create a Tab

```lua
local Tab = Window:Tab("Tab Name")
```

Creates a new tab and returns an object containing the available UI controls.

### 3. Button

```lua
Tab:Button("Button Name", function()
    print("Button clicked")
end)
```

Creates a clickable button that executes the callback when activated.

### 4. Toggle

```lua
Tab:Toggle("Toggle Name", false, function(value)
    print(value)
end)
```

| Parameter | Type | Description |
|---|---|---|
| `text` | `string` | Toggle label. |
| `default` | `boolean` | Initial toggle state. |
| `callback` | `(boolean) -> ()` | Receives the updated state. |

### 5. Slider

```lua
Tab:Slider("Slider Name", 0, 100, 50, function(value)
    print(value)
end)
```

| Parameter | Type | Description |
|---|---|---|
| `text` | `string` | Slider label. |
| `min` | `number` | Minimum value. |
| `max` | `number` | Maximum value. |
| `default` | `number` | Initial value. |
| `callback` | `(number) -> ()` | Receives the selected value. |

**Note:** Slider values are rounded to integers. The maximum value must be greater than the minimum value.

### 6. Dropdown

```lua
Tab:Dropdown("Dropdown Name", {
    "Option A",
    "Option B",
    "Option C"
}, function(value)
    print(value)
end)
```

Creates a dropdown menu and returns the selected option through its callback.

### 7. Notifications

```lua
Window:Notify("Welcome to LiquidGlass!", 3)
```

| Parameter | Type | Description |
|---|---|---|
| `text` | `string` | Notification message. |
| `seconds` | `number?` | Display duration in seconds. Defaults to `3`. |

### 8. Language Settings

Change the interface language:

```lua
Window:SetLanguage("en")
```

Add custom translations to an existing language:

```lua
Window:AddTranslations("en", {
    ["Chào"] = "Welcome",
    ["Cài đặt"] = "Settings"
})
```

`AddTranslations` updates entries for an existing language code.

### 9. Destroy the Window

```lua
Window:Destroy()
```

Destroys the UI and its associated blur effect.

## 🌍 Supported Languages

LiquidGlass includes 16 language options:

| Code | Language |
|---|---|
| `vi` | Vietnamese |
| `en` | English |
| `zh` | Chinese |
| `ja` | Japanese |
| `ko` | Korean |
| `th` | Thai |
| `id` | Indonesian |
| `es` | Spanish |
| `fr` | French |
| `de` | German |
| `pt` | Portuguese |
| `ru` | Russian |
| `ar` | Arabic |
| `hi` | Hindi |
| `it` | Italian |
| `tr` | Turkish |

## ⌨️ Default Controls

| Control | Action |
|---|---|
| `RightShift` | Toggle interface visibility |
| Floating button | Hide or show the interface |
| Window title bar | Drag the interface |
| Search button | Open or close the search field |
| Globe button | Open the language selector |
| Close button | Destroy the interface |

You can customize the keyboard shortcut when creating the window:

```lua
local Window = LiquidGlass.new(
    "Custom UI",
    Enum.KeyCode.Insert,
    2
)
```

## ⚙️ Technical Information

- **Platform:** Roblox
- **Language:** Luau
- **Architecture:** ModuleScript
- **Execution Context:** Client-side
- **UI Container:** `PlayerGui`
- **Visual Effects:** `Lighting` / `BlurEffect`
- **Animation:** `TweenService`
- **Input Handling:** `UserInputService`

## 📋 Requirements

- Roblox client environment.
- A `LocalScript` for initializing the library.
- The LiquidGlass ModuleScript must be accessible through `require()`.

## 📝 Notes

- This library is designed for client-side UI creation.
- UI elements are created locally for the current player.
- The library uses a fixed ScreenGui and BlurEffect name: `LiquidGlass` and `LiquidGlassBlur`.
- Only the controls documented above are currently included in the public API.

## 📄 License

You may customize and integrate LiquidGlass into your own Roblox projects. Please define your preferred redistribution and attribution terms before publishing the library.

---

## 💎 LiquidGlass

**Designed for developers who value clean interfaces, refined visuals, and smooth interactions.**

*Built with Luau. Crafted for Roblox.*
