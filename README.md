# Peblo AI Story Buddy

A Flutter-based interactive storytelling application built for the Peblo Flutter Developer Intern Challenge.

## Features

* Kid-friendly and engaging UI
* AI Story Buddy character
* Text-to-Speech (TTS) story narration using flutter_tts
* Dynamic JSON-driven quiz engine
* Smooth animations and transitions
* Wrong answer feedback with retry support
* Success celebration with confetti animation
* Responsive and lightweight design

## Tech Stack

* Flutter
* Provider (State Management)
* flutter_tts
* confetti
* flutter_animate

## State Management

Provider is used to manage:

* Story narration states
* Audio playback states
* Quiz visibility
* Answer validation
* Success and error states

## Audio & TTS Implementation

The application uses flutter_tts to narrate the story.

Flow:

1. User taps "Read Me A Story"
2. Story narration starts
3. Audio playback state is managed through Provider
4. On narration completion, the quiz is automatically revealed
5. Error states are handled gracefully with retry support

## Data-Driven Quiz Architecture

The quiz engine is completely data-driven.

### Not Hardcoded

* Question text → Loaded from JSON
* Options → Loaded from JSON
* Correct answer → Loaded from JSON
* Option count → Generated dynamically

Example:

{
"question": "What colour was Pip the Robot's lost gear?",
"options": ["Red", "Green", "Blue", "Yellow"],
"answer": "Blue"
}

The UI automatically adapts to quizzes containing 3, 4, 5, or more options without requiring code changes.

## Performance Optimization

* Minimal widget rebuilds using Provider
* Efficient state updates
* Lightweight animations
* Optimized for mid-range Android devices
* Smooth user experience

## Error Handling

* TTS failure handling
* Retry functionality
* Loading states
* User-friendly error messages

## Testing

Validation completed for:

* 3 option quizzes
* 4 option quizzes
* 5 option quizzes
* 6+ option quizzes

Results:

* flutter analyze → No issues
* flutter test → All tests passed

## AI Usage

AI tools were used to assist with:

* Architecture planning
* Code review suggestions
* UI improvement ideas

All final implementation decisions, testing, debugging, and architecture choices were manually reviewed and integrated by the developer.

## Author

Nikhil Bangarwa

Flutter Developer
