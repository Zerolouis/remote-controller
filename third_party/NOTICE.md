# Third-party notices

This repository contains original compatibility-oriented implementation plus small reviewed controller-path adaptations identified below. Complete upstream source trees are not vendored.

| Project | Revision / version reviewed | License | Intended use |
|---|---|---|---|
| LizardByte/Sunshine | `93fc98394f4edd492e21d25b5833d29cef4123cc` | GPL-3.0 | Windows input injection, controller lifecycle and rumble design reference |
| moonlight-stream/moonlight-qt | `2328713f4e7b8442e6bd49238b4eba27031a4d9f` | GPL-3.0 | Client controller polling/mapping reference |
| moonlight-stream/moonlight-common-c | `703a06946861ff82cd33e5e13c59c1b017f7ded9` | GPL-3.0 | Button masks, controller packets and capability negotiation reference |
| LizardByte/Virtual-Gamepad-Emulation-Client | `8d71f6740ffff4671cdadbca255ce528e3cd3fef` / upstream `1.21.222.0` | MIT | Compiled-in virtual Xbox 360 client implementation |
| nefarius/ViGEmBus | 1.22.0 / `v1.22.0` | BSD-3-Clause | External virtual gamepad driver; downloaded from the official release only after explicit user action, never bundled |
| libsdl-org/SDL | 3.4.12 / `f87239e71e42da91ca317a12eefb82cfbf3393eb` | zlib | Physical controller headers and bundled Windows runtime |
| Moonlight ENet fork | `aca87840b57f045a1f7f9299e4b1b9b8e2a5e2f1` | MIT | Candidate reliable UDP transport reference |
| Xiaomi MiSans | User-provided original OTF release | MiSans Font Intellectual Property License Agreement | Unmodified application UI font; not distributed as a standalone font product |

## Imported or adapted controller-path material

| Upstream source | Destination | Use and modifications |
|---|---|---|
| moonlight-qt `app/streaming/input/gamepad.cpp` at `2328713f4e7b8442e6bd49238b4eba27031a4d9f` | `packages/remote_controller_core/native/src/sdl_input_backend.cpp` | Adapted the standard SDL button-to-Moonlight mask ordering to SDL 3 and this project's 32-bit full-state model; Qt, streaming, shortcuts, and audio/video code were not imported. |
| Sunshine `src/platform/common.h` at `93fc98394f4edd492e21d25b5833d29cef4123cc` | `packages/remote_controller_core/native/include/controller_protocol.h` and `native/src/sdl_input_backend.cpp` | Reused GPL-3.0 controller button bit values, including paddles, touchpad, and misc extensions. |
| Sunshine `src/platform/windows/input.cpp` at `93fc98394f4edd492e21d25b5833d29cef4123cc` | `packages/remote_controller_core/native/src/vigem_virtual_controller_backend.cpp` | Adapted the X360 button/report mapping, target lifecycle, and 8-bit-to-16-bit rumble semantics into the project's backend interface; DS4, touch, sensor, Boost, logging, and task-pool code were not imported. |

## ViGEmClient source dependency

- Source repository: `https://github.com/LizardByte/Virtual-Gamepad-Emulation-Client`
- Pinned revision: `8d71f6740ffff4671cdadbca255ce528e3cd3fef`
- Upstream package version: `1.21.222.0`
- Commit archive SHA-256: `2fba3b63c3fdabe2664a30645b0e8ad79e52a11be628f91313d3cdbc698c121c`
- Build behavior: the Native Assets hook verifies the commit archive and extracts only `LICENSE`, the four public/shared headers, two private headers, and `src/ViGEmClient.cpp`. The source is compiled statically into `remote_controller_core.dll`; no separate `ViGEmClient.dll` is redistributed. Offline builds can set the `vigem_source_path` hook user define to a checkout of the exact revision.
- The extracted source files retain their upstream MIT notices, including `Copyright (c) 2017-2023 Nefarius Software Solutions e.U. and Contributors`.
- License copy: `third_party/vigemclient/LICENSE.txt`.

## ViGEmBus runtime installer

- Official release: `https://github.com/nefarius/ViGEmBus/releases/tag/v1.22.0`
- Installer asset: `ViGEmBus_1.22.0_x64_x86_arm64.exe`
- Direct URL: `https://github.com/nefarius/ViGEmBus/releases/download/v1.22.0/ViGEmBus_1.22.0_x64_x86_arm64.exe`
- Exact size: `6,278,576` bytes
- SHA-256: `89220a7865076b342892f98865f3499fb7c4cfd673159e89d352c360fd014c6a`
- Runtime behavior: the application downloads this asset only after an explicit button press, rejects any size or SHA-256 mismatch, stores the verified file under the current user's temporary directory, then re-verifies the pinned size and SHA-256 with Windows BCrypt while holding the file against modification before launching the standard interactive installer through Windows `runas`/UAC. The installer is not committed to this repository or bundled in application releases.
- Signature audit on 2026-07-23: Windows reported a valid Authenticode signature from `Nefarius Software Solutions e.U.` with certificate thumbprint `1F431092EC96A80B41AB5317F53AC02EA6F9B89B`.
- License copy: `third_party/vigembus/LICENSE.txt`.

## SDL binary dependency

- Official VC SDK asset: `SDL3-devel-3.4.12-VC.zip`
- Download URL: `https://github.com/libsdl-org/SDL/releases/download/release-3.4.12/SDL3-devel-3.4.12-VC.zip`
- Archive SHA-256: `8793a153c7eba93b1eb8022fd2356383ec446b2584e43724a72ef68d682813ab`
- Upstream source revision: `f87239e71e42da91ca317a12eefb82cfbf3393eb`
- Build behavior: the Native Assets hook verifies the archive, extracts only headers, the target-architecture `SDL3.dll`, and `LICENSE.txt`, then bundles `SDL3.dll` beside the application. A local extracted official SDK can be selected with the `sdl_sdk_path` hook user define.
- License copy: `third_party/sdl/LICENSE.txt`.

## MiSans UI font

- Copyright/licensor: Xiaomi Technology Co., Ltd.
- Bundled files: the original, unmodified MiSans Regular, Medium, Demibold, Semibold, and Bold OTF files under `apps/remote_controller/assets/fonts/misans/`.
- Use: application interface typography only. The files are not modified, subsetted, developed into derivative fonts, rented, sublicensed, gifted, lent, or offered as a standalone font download/product.
- Required software notice: the application footer states `界面字体 MiSans`.
- License copy: `third_party/misans/LICENSE.zh-CN.txt`.

Future imported code must record the exact source path, revision, original copyright text, modifications, and destination file here.
