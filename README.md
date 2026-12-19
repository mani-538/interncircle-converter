# InternCircle Project 4 — Unit Converter with Navigation

A multi-screen Flutter Unit Converter built in DartPad for InternCircle Project 4, using a shared converter screen driven by configuration data and pure conversion functions.

## Features

- Home menu with cards for **Length**, **Weight**, and **Temperature**
- Reusable `ConverterPage` pushed via `Navigator.push` (with automatic back navigation)
- Data-driven unit factors (`m`, `km`, `cm`, `mile` and `kg`, `g`, `lb`) converted through a base unit
- Formula-based temperature conversion (`C`, `F`, `K`)
- `DropdownButtonFormField` selectors, unit-swap button, invalid-input validation hint, and 4-decimal rounding on display
- Startup `assert` checks in `main()`

## Links

- **DartPad Live Code:** <your-dartpad-link>
- **Home Screenshot:** `./home-screenshot.png`
- **Converter Screenshot:** `./length-converter.png`

## Assertions Used

- `1 km` -> `1000 m`
- `1 mile` -> `1609.344 m`
- `1 kg` -> `1000 g`
- `1 lb` -> `0.45359237 kg`
- `100 C` -> `212 F`
- `0 C` -> `273.15 K`

## Testing Notes

- Verified startup assertions pass before launching the UI
- Opened Length, Weight, and Temperature screens from Home and returned via the back arrow
- Tested invalid/empty text input to confirm the error hint and fallback message appear
- Tested swapping `From` and `To` units and verified 4-decimal output formatting
