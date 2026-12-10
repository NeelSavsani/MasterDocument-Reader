# Master Document Reader

**All Your Files, One Master Reader.**

Master Document Reader is a Flutter-based document reader and
file-management application designed to bring common document formats
and image-to-PDF tools together in one place.

## Features

### Document viewing

-   PDF documents
-   Word documents (`.doc`, `.docx`)
-   Excel spreadsheets (`.xls`, `.xlsx`)
-   PowerPoint presentations (`.ppt`, `.pptx`)
-   Plain-text files (`.txt`)

*Supported formats and viewing capabilities depend on the implementation
and platform-compatible packages in the current project version.*

### File management

-   Browse files stored on the device.
-   View files by document category.
-   Browse device directories.
-   Search for documents.
-   Access recently opened files.
-   Manage favorite files.

### Image editing

The image-editing workflow is designed to provide tools for preparing
and annotating images, including: - Image filters with preview
thumbnails. - Freeform, four-corner perspective cropping. - Doodle and
drawing tools. - Text overlays with adjustable appearance.

### Image to PDF

-   Select multiple images.
-   Preview selected pages.
-   Reorder pages before conversion.
-   Add more images and remove unwanted pages.
-   Choose a PDF filename.
-   Generate a PDF using the selected page order.

*Feature availability may vary by project version. Refer to the current
application build for the implemented functionality.*

## Technology

-   **Framework:** Flutter
-   **Programming language:** Dart
-   **Development tools:** Android Studio / Visual Studio Code
-   **Version control:** Git
-   **Repository hosting:** GitHub

## Project structure

The following is a high-level overview of the main project files and
directories. The actual project may contain additional files.

``` text
masterdocumentreader/
├── android/
├── assets/
├── lib/
│   ├── onboard/
│   ├── services/
│   ├── theme/
│   ├── dashboard_screen.dart
│   ├── all_files_screen.dart
│   ├── directories_screen.dart
│   ├── excel_viewer_screen.dart
│   ├── image_crop_screen.dart
│   ├── image_edit_screen.dart
│   ├── image_to_pdf_screen.dart
│   ├── pdf_viewer_screen.dart
│   ├── ppt_viewer_screen.dart
│   ├── search_screen.dart
│   └── main.dart
├── pubspec.yaml
└── README.md
```

## Getting started

### Prerequisites

Install the following tools:

-   Flutter SDK
-   Dart SDK (included with Flutter)
-   Android Studio or Visual Studio Code
-   Android SDK
-   Git

### 1. Clone the repository

Replace `YOUR_USERNAME` with your GitHub username:

``` bash
git clone https://github.com/YOUR_USERNAME/masterdocumentreader.git
```

### 2. Open the project directory

``` bash
cd masterdocumentreader
```

### 3. Install dependencies

``` bash
flutter pub get
```

### 4. Check the development environment

``` bash
flutter doctor
```

Resolve any required setup issues reported by Flutter before building.

### 5. Run the application

Connect an Android device or start an emulator, then run:

``` bash
flutter run
```

### 6. Build a release APK

``` bash
flutter build apk --release
```

The APK is normally generated at:

``` text
build/app/outputs/flutter-apk/app-release.apk
```

## Platform

-   Android

Other platforms may require additional implementation and testing,
particularly for file access and document-rendering dependencies.

## Development status

Master Document Reader is under active development. Features, supported
formats, compatibility, and user-interface details may change between
versions.

## Contributing

Contributions, bug reports, and suggestions are welcome.

1.  Fork the repository.
2.  Create a branch for your change.
3.  Make and test your changes.
4.  Commit your work.
5.  Open a pull request describing the change.

For bug reports, include the device or emulator, Android version, steps
to reproduce the issue, and relevant error logs where possible.

## License

No license has been specified yet. Unless a license is added to this
repository, all rights remain with the copyright holder. Please contact
the repository owner before redistributing or reusing the project.

## Support

If you find this project useful, consider giving the repository a star
⭐ and sharing feedback.

------------------------------------------------------------------------

**Master Document Reader --- All Your Files, One Master Reader.**
