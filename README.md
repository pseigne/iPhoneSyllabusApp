# iPhone Syllabus App

A SwiftUI app that turns a course syllabus into something you can use: dates, grading, staff, and policies, each in its own section. It is the iPhone companion to the web [Syllabus Analyzer](https://pierceseigne.com/syllabus-analyzer/).

<p>
  <img src=".github/images/info.png" alt="Course information screen" width="240">
  <img src=".github/images/calendar.png" alt="Month calendar with class meetings and due dates" width="240">
  <img src=".github/images/grading.png" alt="Grade breakdown chart" width="240">
</p>

## Features

- **Info:** course description, credits, expected hours, and learning outcomes
- **Calendar:** class meetings, topics, and important dates in a month view, with the option to add them to Apple Calendar
- **Staff:** instructors and teaching assistants, with contact details and office hours
- **Grading:** grade breakdown, late policy, and a what-if calculator that projects your final grade
- **More:** course policies and resources

Four sample syllabi are included, so every section works without uploading anything.

## Run it

You need a version of Xcode with the iOS 26.2 SDK or later.

1. Open `iPhoneSyllabus/iPhoneSyllabus.xcodeproj`.
2. Choose an iPhone simulator running iOS 26.2 or later.
3. Press Run.

### PDF upload

Uploading a PDF needs a running analysis server. The hosted address in the code is no longer online, so uploads fail until you change `uploadURL` in `Core/Networking/SyllabusUploadService.swift`. The [archived backend](https://github.com/pseigne/tldr-syllabus-backend) runs locally at `http://127.0.0.1:5001/upload`; its README covers setup.

## Project layout

Paths are inside `iPhoneSyllabus/iPhoneSyllabus/`.

| Folder | Contents |
| --- | --- |
| `Core/` | Syllabus models, app state, and networking |
| `Views/` | One view per section, plus the course list |
| `Shared/` | Reusable cards and components |
| `Resources/SampleData/` | The sample syllabi |

Built with SwiftUI, EventKit, and Contacts.
