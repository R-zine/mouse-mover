# Assembly

## Fasteners

Use pan-head thread-forming screws sold for plastic. Dimensions below give the nominal thread diameter and length under the head. Check the actual screw shank against the PCB, tray, servo ear, and horn holes before assembly. These holes need to pass the screw freely so that its threads grip the printed receiver.

| Joint | Fastener | Quantity |
|---|---|---:|
| Lid into its bottom-facing bosses | Ø3 × 10, head Ø5.6 or smaller | 4 |
| Servo bracket and matching shim stacks into base posts | Ø3 × 12 | 2 |
| Servo ears through bracket slots into printed shoes | Ø2 × 8 | 2 |
| Perfboard into base standoffs | Ø2 × 6 | 4 |
| Battery standoffs through the recessed base slots | Ø2 × 5 | 4 |
| Battery PCB into the tops of the standoffs | Ø2 × 5 | 4 |
| Disc through the original horn into its underside hub | Ø1.6 × 5, assuming a 1.6 mm horn plate | 2 |
| Original horn onto the servo shaft | Servo's original shaft screw | 1 |

## Build order

1. **Check the fits.** Use `battery_fit` with two `battery_mount` standoffs to check the two PCB screw positions and the surrounding clearance at the USB end. The flat `usb_fit` gauge checks the case opening. The perfboard coupon fit the board at 84 × 64 mm hole spacing. The current defaults use the Ø20.2 keyed switch opening and Ø2.6 pilots for the Ø3 screws. Begin each screw straight and tighten by hand until the joint seats. [Fit coupons](../stl/tests/)
2. **Fit the power module.** Place the four battery standoffs on the raised pads with their narrow ends up. Start four Ø2 × 5 screws through the recessed slots from beneath the base and leave them loose. Solder and route the underside leads before seating the board. Lower the PCB slightly inboard of the left wall, with the battery up, then slide the PCB toward the USB opening. Start the four Ø2 × 5 PCB screws from above. Align the port and tighten the screws from both faces. Check that leads clear the floor and that the actual USB plug seats fully.
3. **Mount the electronics.** Check the perfboard solder joints against the four printed lands, then screw the board down. Snap the switch into the panel with its key aligned and route the wiring with the printed tie loops. Leave slack at the connectors and at the servo, and keep wiring clear of the horn and disc.
4. **Install the servo bracket.** Drop the servo case through the bracket from above with the shaft toward the disc centre. Hold one printed shoe under each slot with the wider side outward. Start the Ø2 × 8 screws through the ears and bracket and align the servo before tightening. Set the bracket on equal shim stacks on both base posts and secure it with the Ø3 × 12 screws. Stacks of 0, 1, 2, 3, and 4 mm per post give disc offsets of −2, −1, 0, +1, and +2 mm. Start with a 2 mm stack on each post.
5. **Install the disc.** Drive the short Ø1.6 screws through the horn and into the blind pilots underneath the disc. Centre the servo within its intended sweep, engage the original horn, and use the centre access hole to install the original shaft screw. Apply matte textured paper within the disc edge. Leave the centre access hole open or uncover it when servicing the horn.
6. **Close and test.** Place the lid over the disc and seat its registration tabs. Use a long slim driver through the four bottom bores to tighten the lid screws. Check the full powered sweep for rubbing before placing the mouse. Shift the mouse until its sensor is off-axis over the moving texture and its feet sit on the stationary deck. If needed, position equal-height printed strips under the feet and secure them to the deck with thin removable tape. Check that the disc spins freely with the mouse in place.

Remove the four lid screws for servicing. Lift the lid vertically over the disc. To remove the battery PCB, undo its four top screws, slide it away from the USB opening, and lift it out. Remove the disc and original horn before changing the servo shim stacks.
