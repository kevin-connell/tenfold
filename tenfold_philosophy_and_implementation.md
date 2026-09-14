# Tenfold — Philosophy & Implementation

## Philosophy

### Values Before Goals

A goal without meaning is not worth completing. Tenfold begins with a grounded connection to what is personally important rather than assuming that commonly prescribed goals are inherently valuable.

People's ideas about how they *should* live can become clouded by expectations from other people, culture, productivity norms, or narrow ideas of self-improvement. Tenfold should help users identify what actually matters to them before asking them to optimize their behavior.

The purpose is not to become more productive for its own sake. It is to help people live more consistently with their own values.

### A Holistic View of a Life

A meaningful life is multidimensional. Health and exercise may matter, but so can relationships, creativity, sexuality, maintaining one's environment, rest, recreation, and other personally meaningful activities.

Tenfold therefore intentionally expands the definition of what is worth tracking. Spending time with friends, making art, or being intimate with a partner may not conventionally be called "habits," but they can be meaningful expressions of a person's values.

The system should help users notice areas of life that they might otherwise overlook rather than allowing them to become narrowly optimized around one domain.

The desired outcome is a more holistic picture of one's life and, ultimately, less regret about the things that mattered but were repeatedly neglected.

### Momentum Over Perfection

The central behavioral problem Tenfold is intended to address is the cycle of perfectionism:

1. A person feels they are failing to live as they want.
2. Shame and regret build.
3. They respond with an intense, highly ambitious plan.
4. Life inevitably disrupts the plan.
5. The deviation is interpreted as failure.
6. The person disengages.
7. The cycle eventually begins again.

Tenfold is designed to break this cycle.

Consistent action matters, but consistency does not mean executing an ideal plan perfectly. A person can have periods of inactivity and still maintain meaningful momentum if they continue returning to what matters.

A seven-day gap should not erase six months of effort. A week with fewer workouts can still be a meaningful week if it contained other things the person values.

The goal is sustainable return, not uninterrupted execution.

### Consistency Without Shame

Tenfold should make it possible to acknowledge missed behavior without turning that information into a judgment of the person.

There are no penalties, broken streaks, negative warnings, or other mechanisms designed to make users feel bad about falling short. A zero-point day is allowed to simply be a zero-point day.

The system should encourage the user to return the next day without shame.

This is not an argument against accountability. The data should remain honest. Rather, Tenfold separates honest measurement from moral judgment.

### "In Spirit" Over Literal Compliance

Human behavior does not always fit neatly into predefined rules. A meaningful behavior can take different forms depending on context, circumstances, energy, and the individual's intentions.

Tenfold therefore uses an "in spirit" model of completion.

A user might define "Work Out" as 40 minutes of strength training with at least five movements, but a different form of meaningful physical activity may still satisfy the underlying intent. Thirty minutes of yoga or a two-hour hike might reasonably count toward a broader "Cardio" concept even though neither literally matches running.

"In spirit" means that the user is trusted to determine whether an action genuinely honored the intent of the habit.

The app should provide useful definitions and examples without pretending that it can perfectly judge whether a person's behavior was meaningful.

### Meaningful Resistance

The most useful things to track are not necessarily the things that are easiest or most obviously "good."

A strong candidate for Tenfold is something that is both:

- personally important, and
- difficult to consistently achieve.

This can be understood as **meaningful resistance**: an area where the person cares about the outcome but has historically struggled to translate that intention into consistent action.

A habit that is highly important but completely automatic may not need Tenfold. A behavior that is difficult but personally unimportant should not be imposed on the user either.

Point values should therefore reflect the user's personal relationship with the behavior rather than a universal hierarchy of what is objectively difficult or important.

### Self-Trust and Honest Reflection

Tenfold is deliberately built around trust in the user.

The app does not need to determine whether a user "really" completed a habit. Its role is to provide structure, make patterns visible, and allow the user to make honest judgments.

The system should reflect rather than evaluate.

Data such as totals, averages, and pace can show what happened without labeling the user as successful or unsuccessful. Over time, this can support self-awareness and self-trust rather than dependence on external validation.

### Identity Through Action

Repeated action can become evidence about who a person is.

When someone consistently acts on things they have identified as important, they can begin to experience themselves as someone who actually lives according to those values. The desired psychological shift is not simply "I completed my habits," but "I am living more like myself."

The user's own description of the desired outcome is especially important: after sustained use, they should feel **more strongly themselves**.

Tenfold is therefore concerned with self-coherence: identifying what matters, acting on it, and seeing evidence that one's life reflects those priorities.

---

## Implementation

### The 10-Point Daily Target

Tenfold uses a fixed daily target of 10 points. The target is intentionally stable rather than configurable.

The fixed target provides a consistent reference point while allowing the contents of the system to evolve. Users can change which behaviors they track and how those behaviors are weighted without changing the basic framework.

The target should not become a pass/fail threshold. Ten points is a useful reference for daily balance, not a requirement that determines whether the day was successful.

### Binary Completion

Each habit is either completed or not completed.

There is no partial credit. However, binary completion does not mean rigid behavioral rules. The combination of binary completion and "in spirit" interpretation gives the system a simple interface while preserving real-world flexibility.

The user makes the judgment; the app records it.

### Habit Definitions

Habits should have accessible, recognizable titles such as "Work Out," "Cleaning," "Cardio," "Light Activity," "Make Art," or "See Friends."

Each habit should also have a user-defined description and examples that clarify its intended meaning.

The description should function as an anchor rather than a contract. Examples can communicate the spirit of the behavior while leaving room for legitimate variations.

The UI should explicitly communicate that users do not have to follow an example literally for the behavior to count.

### Categories as a Prompt for Holistic Thinking

Onboarding should present categories of life rather than immediately asking users to invent a list of habits.

Potential categories include:

- Health
- Relationships
- Creativity
- Home / Maintenance
- Personal Growth
- Joy / Recreation
- Other

Each category can provide examples of meaningful behaviors. Users can select examples that apply to them and add custom behaviors.

The purpose of categorization is not to force users to balance every category. It is to broaden their field of attention and prompt consideration of areas they may not have thought to track.

### Habit Selection Before Detailed Definition

The initial selection stage should be lightweight. Users first identify behaviors that matter to them without immediately having to configure every detail.

This preserves the exploratory quality of onboarding: first ask "What matters?" and only afterward ask "What does this mean for you?"

The user should be encouraged to start with a manageable set and add more later rather than constructing a perfect life system before using the app.

### Habit Questionnaire

For each selected habit, onboarding can collect:

- Title
- Description
- Examples
- Current frequency
- Desired frequency
- Importance
- Difficulty / resistance

The frequency questions should be treated as contextual information rather than quotas. Tenfold is not fundamentally a frequency tracker, and desired frequency should not become an implicit requirement.

Importance and difficulty are especially important because they establish the user's personal definition of meaningful resistance.

### Personal Importance and Difficulty

Users should rate each habit on two dimensions:

**Importance:** How much does this matter to me?

**Difficulty:** How hard has it been for me to do this consistently?

These are personal measurements, not universal judgments.

The same behavior can be a poor Tenfold habit for one person and a good one for another. For example, making one's bed may be highly important but automatic for one person, while being difficult but unimportant for another. Neither relationship necessarily makes it a useful habit to track.

This distinction should be taught during onboarding.

### Future-Oriented Prioritization

Rather than asking users to declare which habits are "most important," onboarding should acknowledge that multiple things can be deeply important.

A better prioritization prompt is:

> **Think six months from now. Which consistent efforts do you think would have the biggest impact on your life?**

This creates a future-oriented tradeoff without implying that lower-ranked behaviors are unimportant.

The resulting ranking can be used as additional calibration data, including by a future AI-based recommendation system.

### Point Calibration

Point values should translate the user's personal importance and difficulty into a constrained 10-point system.

The goal is not to discover an objectively correct point value. It is to create a useful representation of the user's priorities and meaningful resistance.

A first version can use a deterministic mathematical calibration based on importance, difficulty, and potentially future-oriented priority. A later version could use AI to make more nuanced suggestions.

The user should always have final authority over the result.

The calibration process should also discourage optimization for points. Users should not be encouraged to manipulate the system to maximize a score; points exist to represent meaningful priorities, not to become the objective themselves.

### User Adjustment and Autonomy

After calibration, users should be able to adjust point values.

The system can recommend a starting configuration, but it should never imply that the recommendation is objectively correct.

This reinforces the broader philosophy: Tenfold provides structure and reflection, while the user remains the authority on what matters in their own life.

### Planning Without Obligation

The "Pin for Today" feature should represent intention without turning intention into commitment.

A pinned habit means:

> "This is something I intend to make space for today."

It does not mean:

> "I promised I would do this, and I failed if I don't."

Pins should not affect completion or points until the habit is actually completed.

### Cumulative Statistics

Statistics should emphasize trajectory rather than isolated performance.

Useful measures include:

- Lifetime points
- All-time daily average
- Weekly average
- Pace relative to the 10-point baseline

The pace calculation should communicate direction without moralizing. "18 points ahead of pace" and "3 points behind pace" are descriptive rather than judgmental.

The user should be able to see that a period of lower activity is part of a much larger history rather than a reset.

### Historical Integrity

Past records should remain meaningful.

When a habit's point value changes, the new value applies to future dates. Historical days retain the value that was applicable when they occurred.

This is both a technical and philosophical requirement: the system should preserve the user's actual history rather than rewriting it to fit the present.

### Graceful Retrospective Logging

Users should be able to enter recent days after the fact because real life does not always allow daily logging.

The system should not create midnight anxiety or make users feel that they are "screwed" because they forgot to log.

A future implementation could use a soft grace period for editing or distinguish retrospective entries without preventing them. Any integrity mechanism should remain unobtrusive and subordinate to the goal of sustained engagement.

### Neutral Feedback

The app should avoid language and visual mechanisms that imply moral failure.

Avoid:

- Broken streaks
- Penalties
- Red warnings
- Shame-oriented messages
- "You failed"
- "You missed your goal"
- Punitive resets

Prefer:

- Descriptive statistics
- Neutral comparisons
- Cumulative totals
- Gentle acknowledgment
- Opportunities to return

The app should be capable of saying what happened without telling the user what to feel about it.

### The Onboarding Experience

Onboarding should be educational rather than merely configurational.

The user may arrive expecting a conventional habit tracker, so the experience should deliberately demonstrate how Tenfold differs:

1. **Introduction:** Explain that the system is about living in alignment with what matters, not maintaining perfect habits.
2. **Reframe:** Explain momentum, flexibility, and the absence of shame-based mechanics.
3. **In Spirit:** Demonstrate how a behavior can have a clear intent without requiring literal compliance.
4. **Holistic Exploration:** Present life categories and examples that expand the user's conception of what is worth tracking.
5. **Selection:** Let the user select existing examples or create custom behaviors.
6. **Definition:** Help the user articulate what each behavior means to them.
7. **Reflection:** Ask about importance, difficulty, and relevant frequency information.
8. **Prioritization:** Use the six-month impact question to help establish relative priority.
9. **Calibration:** Suggest point values for a 10-point system.
10. **Adjustment:** Give the user final authority over the configuration.
11. **Begin:** Emphasize that the system is now a flexible framework, not a perfect plan.

The onboarding should create an early "aha" moment: the user should understand that Tenfold is not asking them to become a better habit tracker. It is asking them to think more carefully about what makes a life meaningful and then create a practical structure for acting on it.

### The Long-Term Test

The ultimate measure of Tenfold is not whether users maintain a perfect tracking record.

After six months, a successful user should have:

- A better understanding of what is genuinely important to them
- A broader and more holistic view of the life they want to live
- More consistent action toward those values
- Less shame when life disrupts their plans
- Greater ability to return after periods of inactivity
- More evidence that their actions reflect who they want to be
- Less regret about consistently neglecting things that matter

The system succeeds when users do not merely become better at using Tenfold. They become better at recognizing and living what matters to them.
