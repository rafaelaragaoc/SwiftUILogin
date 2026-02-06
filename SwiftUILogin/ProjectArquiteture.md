ProjectRoot/
├── App/ (AppDelegate, DI Container)
├── Features/ (Organizado por domínio de negócio)
│   └── MovieSearch/
│       ├── Presentation/
│       │   ├── Views/
│       │   └── ViewModels/
│       ├── Domain/
│       │   ├── Entities/
│       │   ├── UseCases/
│       │   └── RepositoryProtocols/
│       └── Data/
│           ├── Repositories/
│           ├── API/
│           └── DTOs/
├── Common/ (Utils, Extensions, UI Components)
└── Infrastructure/ (NetworkManager, PersistenceStore)
