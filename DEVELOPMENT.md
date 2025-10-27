# Development Guidelines

## Code Standards

### Dart/Flutter Code Style
- Follow official Dart style guide
- Use meaningful variable and function names
- Add documentation comments for public APIs
- Keep functions small and focused (max 50 lines)
- Use const constructors where possible

### File Organization
- Group imports: Flutter SDK, third-party packages, local imports
- Keep files under 500 lines when possible
- Use meaningful file and folder names
- Export common modules through barrel files

### Git Workflow
- Create feature branches for new development
- Use descriptive commit messages
- Keep commits small and focused
- Test before pushing to main branch

## Testing Requirements

### Unit Tests
- All service classes must have unit tests
- All model classes must have unit tests
- Aim for 80%+ code coverage
- Test both happy path and error cases

### Widget Tests
- Test critical user flows
- Test form validation
- Test navigation between screens
- Test state changes and UI updates

### Integration Tests
- Test database operations
- Test CSV export functionality
- Test app startup and initialization

## Performance Guidelines

### Database Optimization
- Use indexed queries for frequent searches
- Implement pagination for large datasets
- Use transactions for bulk operations
- Cache frequently accessed data

### UI Performance
- Use const widgets where possible
- Implement lazy loading for lists
- Optimize image loading and caching
- Profile app performance regularly

## Security Considerations

### Data Protection
- Validate all user inputs
- Sanitize data before database storage
- Handle sensitive data appropriately
- Implement proper error handling

### Privacy
- Keep all data local by default
- Inform users about data usage
- Provide data export/delete options
- Follow platform privacy guidelines

## Build and Deployment

### Development Builds
```bash
flutter run --debug
```

### Release Builds
```bash
flutter build apk --release
flutter build appbundle --release
```

### Testing
```bash
flutter test
flutter test --coverage
flutter analyze
```

## Documentation Requirements

### Code Documentation
- Document all public classes and methods
- Include usage examples for complex functions
- Document any non-obvious behavior
- Keep documentation up to date

### README Updates
- Update feature list as features are completed
- Document any new dependencies
- Update build instructions if needed
- Include troubleshooting information