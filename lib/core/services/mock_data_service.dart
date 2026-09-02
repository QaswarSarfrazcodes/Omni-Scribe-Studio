import '../../features/generation/domain/entities/generation_entity.dart';
import '../../features/auth/domain/entities/user_entity.dart';

class MockDataService {
  static const UserEntity defaultUser = UserEntity(
    id: 'usr-qaswar-101',
    email: 'qaswar.sarfraz@omniscribe.studio',
    fullName: 'Qaswar Sarfraz',
    avatarUrl: null,
    isAdmin: true,
    isPro: true,
    credits: 48,
  );

  static final List<GenerationEntity> initialProjects = [
    const GenerationEntity(
      id: 'demo-1',
      title: 'Building Modern AI Agent Systems in 2026',
      videoUrl: 'https://sample-videos.com/video.mp4',
      blogMarkdown: '''# Building Modern AI Agent Systems in 2026

The modern landscape of agentic AI is evolving faster than ever. Instead of monolithic prompt engineering, multi-agent orchestration frameworks allow software engineers to build resilient, self-healing developer pipelines.

### 🌟 Key Pillars of Agentic Architecture
1. **Autonomous Tool Selection**: Agents dynamically determine the best APIs, shell tools, and scripts at runtime.
2. **Continuous Feedback Loops**: Critic units review drafts prior to human verification.
3. **Subagent Delegation**: High-order planner units decompose work into focused workers.

```dart
class FreshMintTheme {
  static const bgPrimary = Color(0xFFE7FFF2);
  static const accentFill = Color(0xFFB7F3D0);
  static const accentDeep = Color(0xFF12805A);
}
```

### 🚀 Production Deployment
When deploying agent systems to Google Cloud Run, leverage server-sent events (SSE) for low latency streaming and automatic fallback scaling.''',
      linkedinPost: '''🚀 AI agents aren't just the future — they are the present of production software engineering.

Here is how we structured our multi-agent pipeline at OmniScribe Studio:

1️⃣ Audio/Video extraction via Whisper-v3
2️⃣ Parallel drafting across Markdown, LinkedIn & Threads
3️⃣ AI Refiner chat with live token streaming
4️⃣ Automated 4K thumbnail synthesis via Imagen 3

What is your biggest bottleneck when repurposing video content? Let's discuss below! 👇

#AI #Flutter #GoogleCloud #SoftwareEngineering''',
      twitterThread: [
        '1/5 🧵 How to convert a 5-minute video into 3 viral social formats in 15 seconds:',
        '2/5 First, we run local Whisper extraction with silence detection to parse timestamps.',
        '3/5 Then, specialized agents draft platform-tailored hooks simultaneously for Dev.to, LinkedIn, and X.',
        '4/5 Finally, photorealistic cover art is synthesized with Google Imagen / Flux.',
        '5/5 Try out the open-source pipeline in OmniScribe Studio today! 🚀 #BuildInPublic',
      ],
      timestamps: [
        {'time': '00:00', 'title': 'Introduction & Agent Architecture'},
        {'time': '01:15', 'title': 'Whisper Extraction Pipeline'},
        {'time': '02:40', 'title': 'Multi-Agent Synthesis Demo'},
        {'time': '03:50', 'title': 'Cover Art & Voice Export'},
        {'time': '04:30', 'title': 'Outro & Summary'},
      ],
      coverImageUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?auto=format&fit=crop&w=1200&q=80',
      imagePrompt: 'Modern glowing geometric neural network nodes with holographic mint emerald lighting, 4K digital art',
      tone: 'Developer',
      durationFormatted: '4:30',
      timeAgo: '2 hours ago',
      wordCount: '1,240 words',
      status: 'completed',
    ),
    const GenerationEntity(
      id: 'demo-2',
      title: 'Microservices vs Monolith in 2026: The Reality',
      videoUrl: 'https://sample-videos.com/video2.mp4',
      blogMarkdown: '''# Microservices vs Monolith in 2026: The Reality

Teams spend millions migrating to microservices only to realize that distributed transaction latency and observability overhead eat their developer velocity.

### Why Modular Monoliths Win
- Zero network hops between bounded contexts
- Single CI/CD deployment pipeline
- Instant local debugging without Kubernetes clusters

```yaml
services:
  app:
    image: omniscribe-core:latest
    ports:
      - "8080:8080"
```''',
      linkedinPost: '''💡 Are you over-engineering your backend in 2026?

A deep dive into why 70% of high-growth startups are migrating back from microservices to Modular Monoliths:

• 4x faster CI/CD build times
• 60% lower AWS/GCP bills
• Simpler database schema migrations

Drop your architecture stack in the comments! 👇 #Backend #DevOps #SystemDesign''',
      twitterThread: [
        '1/4 🧵 Why your startup probably does NOT need microservices in 2026:',
        '2/4 Distributed transactions add exponential latency and complex distributed tracing overhead.',
        '3/4 A well-architected modular monolith delivers 99% of the benefits at 10% of the maintenance cost.',
        '4/4 Start simple, measure bottlenecks, split only when scaling boundaries require it.',
      ],
      timestamps: [
        {'time': '00:00', 'title': 'The Microservices Hangover'},
        {'time': '03:20', 'title': 'Cost & Latency Benchmarks'},
        {'time': '08:45', 'title': 'Modular Monolith Blueprint'},
        {'time': '12:15', 'title': 'Migration Guide & Takeaways'},
      ],
      coverImageUrl: 'https://images.unsplash.com/photo-1550751827-4bd374c3f58b?auto=format&fit=crop&w=1200&q=80',
      imagePrompt: 'Futuristic datacenter servers with holographic fiber optic conduits, glowing emerald aesthetic',
      tone: 'Executive',
      durationFormatted: '12:15',
      timeAgo: 'Yesterday',
      wordCount: '2,180 words',
      status: 'completed',
    ),
    const GenerationEntity(
      id: 'demo-3',
      title: 'Product Design Systems Keynote: Fresh Mint & OLED Dark',
      videoUrl: 'https://sample-videos.com/video3.mp4',
      blogMarkdown: '''# Product Design Systems Keynote

Crafting canonical token systems that scale across iOS, Android, and Web requires a strict mathematical spacing and elevation model.''',
      linkedinPost: '''🎨 Fresh Mint & Holographic OLED Dark: Designing design systems that WOW users on first glance.''',
      twitterThread: [
        '1/3 🧵 The secret to modern Flutter design systems is strict token mapping.',
        '2/3 Separate semantic roles (accentFill, accentDeep) from raw hex codes.',
        '3/3 Result: seamless dark mode toggling in zero extra lines of widget code.',
      ],
      timestamps: [
        {'time': '00:00', 'title': 'Design Tokens 101'},
        {'time': '04:10', 'title': 'Light & Dark Palettes'},
        {'time': '08:45', 'title': 'Q&A Session'},
      ],
      coverImageUrl: 'https://images.unsplash.com/photo-1507238691740-187a5b1d37b8?auto=format&fit=crop&w=1200&q=80',
      imagePrompt: 'Sleek luxury product interface glassmorphism floating cards, soft mint and neon accents',
      tone: 'Casual',
      durationFormatted: '8:45',
      timeAgo: '3 days ago',
      wordCount: '1,650 words',
      status: 'completed',
    ),
  ];
}
