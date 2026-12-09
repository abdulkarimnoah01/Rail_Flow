<p align="center">
  <img src="docs/images/icon.png" alt="Rail Flow icon" width="180">
</p>

<h1 align="center">Rail Flow</h1>

<p align="center">
  <b>Procedural railway for Houdini Solaris.</b><br>
  A curve in, a fully dressed track out: rails, ballast, sleepers, fasteners and scattered dressing, as USD.
</p>

![A train passing on a Rail Flow railway in a courtyard](docs/images/main_render.jpg)

*The railway, ballast and dressing in the foreground are generated with Rail Flow (Karma, composited over the plate).*

## What it does

Rail Flow is a Houdini digital asset (`rail_flow::rail_flow::2.3`, a LOP node) that builds a railway along a curve:

* **Track**: rails swept from a cross section, ballast with an edge and an apron, sleepers and fasteners picked from variant sets.
* **Exact sleeper spacing**: sleepers are placed exactly *Sleeper Spacing* apart (or a clear *Gap* apart, edge to edge) whatever the length of the curve.
* **Bank / cant**: the whole section leans on a curve, set by hand or automatically from the curvature.
* **Individual rail height**: left and right rails can be lifted separately.
* **Several tracks** (up to 9) that follow the main spine, converge or diverge, and share or change the main track's settings, with the ground between them filled.
* **Ground features**: strips of ground past the toe, each choosing which dressing lands on it.
* **Dressing**: rocks, bolts, twigs, grass, dead leaves, decals and rubble scattered as USD point instancers, with colour variation.
* **Shading and AOVs**: material assignments and a preview AOV setup.

Everything ends up as plain USD in your stage, ready for Karma or any other Hydra / USD renderer.

## How it works

```mermaid
flowchart LR
    A["Spine<br/>Built-in / Curve File / Drawn Curve /<br/>Stage Curve / Input SOP Create"] --> B["Track builder<br/>(SOP asset rail_flow 0.2)"]
    B --> C["Railway<br/>rails, ballast, sleepers, fasteners"]
    C --> D["Extra tracks + ground features"]
    D --> E["Dressing<br/>(Rail Flow Scatter x N)"]
    E --> F["Materials + AOVs"]
    F --> G["USD stage<br/>meshes + PointInstancers"]
```

### 1. The spine

Everything follows one curve. *Setup > Spine* takes it from a built-in demo spine, a curve file, a curve **drawn** inside the node (dive in and edit `EDIT_CURVE`: move, delete or insert points), a **curve prim in the input stage**, or an **Input SOP Create**.

### 2. The track is stacked by construction

Everything stacks on the ballast. These are offsets above the spine, not absolute heights, so the track stays assembled on a gradient:

![Cross section of the track](docs/images/cross_section.svg)

Fasteners sit at exactly half the gauge, so they stay centred on the rails when the gauge changes. Sleepers and fasteners each draw randomly from their variant sets along the track (*Variants*, *Variant Seed*).

### 3. Sleepers: exact spacing

![Exact sleeper spacing](docs/images/sleeper_spacing.svg)

*Exact Spacing* (Sleepers folder) puts sleepers precisely a *Sleeper Spacing* apart from a *Start Offset*, with fasteners following. *Space By > Gap Between Sleepers* spaces them by a clear *Gap* instead.

### 4. Ballast, bank and rails

* **Ballast**: *Top Width*, *Shoulder*, *Height*, edge and vertical noise (each at the centre, crown edge, shoulder, toe and apron edge), an **apron** that follows the toe, an optional extra apron, *Keep Above Ground* and a *Toe Tilt* that sets how the ground beyond the toe falls away.
* **Bank**: *Bank Angle* and *Auto Bank* (with *Max Auto Bank* and smoothing) lean the whole section like a railway on a curve: the ballast top and shoulder lean, and the sleepers, rails and fasteners lean with them. The ground beyond keeps its *Toe Tilt* on top of the banked toe.
* **Rails**: cross-section scale, optimised cross section with a *Wear Tolerance*, bevel, polish (roughness, metalness, reflectance, coat), *Rail Lift* and *Individual Rail Height* (left and right lifts).

### 5. Several tracks and ground features

![Several tracks side by side, the ground between them filled, a fifth fanning away](docs/images/multi_track.png)

*Four tracks side by side with the ground between them filled, a fifth fanning away, a toe lip, a scatter-only spill and a grass verge (Karma CPU).*

*Tracks*: *Extra Tracks* (0 to 8) adds whole tracks built by the same asset as the main one. They follow the main spine at a *Track Spacing* (*Layout*: right, left, or alternating) or take a curve file of their own, and share the main track's gauge, sleepers and ballast until a track's *Same As Main Track* is switched off. *Converge / Diverge* gives a track a second spacing at its far end. *Merge Ground Between Tracks* fills the gap between neighbouring beds with one surface (*Largest Gap To Fill*, *Sag*, *Lumps*).

*Ground*: *Ground Features* (0 to 8) are strips past the toe (a toe lip, a spill of stone thinning out, a verge). Each has a start and width (tapering if asked), a height and noise at each edge, and says **which dressing layers land on it** and at what density and size. *Display* chooses scatter only, proxy, render with a material, or render as matte.

### 6. Dressing

Rocks (mid and small), bolts, twigs, grass (main and side), dead leaves, decal layers and brick rubble are scattered by the **Rail Flow Scatter** asset: each layer is a USD **PointInstancer** with its own density, size, orientation and seed, restricted to the surfaces you choose (ballast, apron, ground features). *Shading* adds colour variation to rocks and grass. The AOV tab sets up a preview AOV.

![Close-up of the track](docs/images/closeup.png)

## Quick start

1. **Install** (tested with Houdini 20.5): download `Rail_Flow-v<version>.zip` from the [latest release](https://github.com/abdulkarimnoah01/Rail_Flow/releases/latest), unzip it where you want to keep it, double-click `Install_Rail_Flow.bat` and restart Houdini. It writes a Houdini package that points at that folder for every Houdini version it finds. By hand: copy `rail_flow.json` to `$HOUDINI_USER_PREF_DIR/packages/` and set `RAIL_FLOW` to this folder. (`Install_Rail_Flow.bat -Check` / `-Uninstall` / `-Versions 20.5` work too.)
2. In Solaris (`/stage`), press **Tab** and create **Rail Flow**. With *Spine* on *Curve File* it builds the bundled demo spine at once.
3. Change *Spine* to your own curve, set *Track Length*, and open the *Track*, *Tracks*, *Ground* and *Dressing* tabs.
4. Connect it to your camera, lights and a render node as usual.

> **Textures.** The materials read Megascans textures that are **not included** (they are not redistributable). Set the environment variable `MEGASCANS_LIBRARY` to your own Megascans library folder to have the shaders find them, or re-point the texture paths in the material network. Without textures the geometry, scatter and spacing all work; only the shading is plain.

## Updating

Close Houdini and double-click **`Update_Rail_Flow.bat`** in the install folder. It asks GitHub for the latest release, and if it is newer than the `VERSION` file it downloads it and copies it over the folder. Nothing is deleted, so the older HDA versions your shots use stay next to the new ones. `Update_Rail_Flow.bat -Check` only reports the installed and latest versions. (A folder cloned with git is updated with `git pull`.) Restart Houdini afterwards.

## Rail Flow family

| Asset | Context | What it is |
|---|---|---|
| `rail_flow::rail_flow::2.3` | LOP | The railway: the node above |
| `rail_flow::rail_flow::0.2` | SOP | The track builder used by 2.3: rails, ballast, sleepers, fasteners |
| `rail_flow::rail_flow_scatter::1.0` | LOP | One dressing layer: scatter any prototypes as a USD PointInstancer |
| `rail_flow::rail_flow_aovs::1.0` | LOP | A preview AOV setup for the dressing |
| `rail_flow::rail_dust::1.14` | LOP | Dust, debris and leaves from any simulated or authored points |
| `rail_flow::rail_flow_shadow_layer::1.1` | LOP | A holdout shadow layer so the railway catches shadows only |
| `rail_flow::rail_dust_picker::1.0` | SOP | Pick points to remove at SOP level |

### Rail Dust

Turns any **points** into instanced dust: rocks, twigs and leaves, **or your own objects**.

```mermaid
flowchart LR
    P["Points<br/>input stage, a USD file,<br/>or a SOP Create"] --> R["Point Reduction<br/>Keep %, bounding box, along an axis"]
    R --> K["Remove picked points<br/>(by particle id)"]
    K --> M["Mix + size + tumble<br/>per particle id"]
    O["Objects (second input)"] --> M
    M --> I["Instancers<br/>render + viewport proxy"]
    I --> V["Velocity blur + AOVs"]
```

* Loads any USD points file, or takes points from the input stage (a SOP Create works: it gives every point an id).
* **Point Reduction**: keep a percentage, inside or outside a box, or graded along an axis; the box can be shown in the viewport.
* **Remove Picked Points**: dive into the editable `pick_points_sop` (a SOP Create inside the node), select points in the SOP viewport and they are removed live, on every frame, by particle id. *Pick Frame* chooses the frame you pick at.
* **Scatter Objects**: a second input takes any objects (built-in rocks / twigs / leaves, your objects, or both) with a weight and a size.
* **Velocity Blur** and **instance AOVs** (type, id, speed, per-prototype and per-type masks, `dust_custom` for your own objects).
* **Settings Transfer**: copy all settings as a one-line code, or take them from another Rail Dust node of any older version.

### Rail Flow Shadow Layer

A Karma holdout setup: the railway is a **matte shadow catcher**, so objects and dust cast shadows on it and the render holds only the shadows (plate, objects, shadow and beauty layers come out separately).

![Shadow layer: plate, shadow matte, beauty with objects, comp](docs/images/shadow_layer.png)

## Repository layout

```
VERSION    the installed release
Install_Rail_Flow.bat / Update_Rail_Flow.bat   installer and updater
otls/      the digital assets (latest version of each)
assets/    baked models and the demo spine
           geo/, v01/   sleepers, fasteners, rail profile, rocks, grass, twigs, leaves, bolts, rubble
           curves/      demo spine
docs/      images and diagrams
```

Houdini 20.5 (Karma / Solaris) is the tested version. The assets find `assets/` relative to their own `.hda` file, so keep the folder structure intact and it works wherever it is loaded from; `RAIL_FLOW` (set by the package) takes priority.

## Credits and licence

Rail Flow is built and maintained by [@abdulkarimnoah01](https://github.com/abdulkarimnoah01) and released under the [MIT licence](LICENSE). The baked geometry in `assets/` was prepared for a production railway and is included for use with these assets. Megascans textures are the property of their owners and are not included.
