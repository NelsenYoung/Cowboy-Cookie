# Adding art

Put a PNG in the right folder with the right name, push it, and the game picks it up the
next time the project is opened in Godot. No scene or script changes are needed.
Capitals, spaces and punctuation in names don't matter.

| What | Where | Size |
| --- | --- | --- |
| Attraction | `Attractions/Pool Table.png` | 256x256 |
| Character at an attraction | `Characters/Pool Table(Donut Don).png` | 256x256, drawn on the same canvas as the attraction |
| Character portrait (optional) | `Icons/Donut Don.png` | 256x256 |
| Trinket | `Trinkets/Donut Don.png` | any square |
| Drink on the bar | `Drinks/Whole Milk(Full).png`, `(Mid)`, `(Empty)` | 720x85 |

- **Replacing art:** save over the file with the same name.
- **New character:** add a pose, e.g. `Table(Banana Bob).png`. Banana Bob starts visiting with
  default stats. Make a `.tres` in `Resources/characters` to choose stats and a description.
- **New attraction:** add the attraction and at least one character pose for it. It then
  appears in the shop at a default price.
- **Several seats:** add the seat number after the brackets, e.g. `Poker Table(Banana Bob) 2.png`.
- **Other sizes** are scaled to fit the 256x256 canvas.
- **Missing art** shows as a magenta and black square. Misnamed files are listed as warnings
  in Godot's Output panel.
