---
title: "Experience, access and the limits of comparison"
description: "Which distinctions can be recovered from action and observation? A criterion, a countermodel and an experiment with competing outcomes."
---

# Experience, access and the limits of comparison

Someone learning to notice the instant an image changes may gain a new distinction, a new word for a familiar distinction, or a better memory for the previous image. These are different achievements. The first-person encounter is the starting point for phenomenology. The scientist additionally needs a way to tell those possibilities apart.

## What a protocol identifies {#access}

Specify the actions an investigator or practitioner can take and the readings they can obtain. A reading may be an immediate comparison, a later description, a movement or an instrument signal. Two states are operationally equivalent when every permitted finite sequence of actions followed by any permitted reading has the same result. Agreement now need not survive an intervention.

**Criterion.** An attribution can be recovered exactly from these classes if and only if it is constant on each class. When it exists, the decoder is unique on the classes. In one direction any decoder must give one answer for one class; in the other, evaluating the attribution on a representative is independent of that choice. The theorem is about the *existence* of a decoder for a given attribution. It supplies neither the attribution nor a learning algorithm. It concerns a deterministic system; with noisy participants one must specify distributions, error rates, repeated measures and the population to which an estimate transfers.

In [Autogeny](https://github.com/old8man/math-foundations/blob/main/lean4-mf-kernel/MathFoundations/Autogeny/ActionObservation.lean) the equivalence is constructed from actions and is preserved by their continuation. The proof uses that very construction: `finiteProbeCriterion`. In [Diakrisis](https://diakrisis.gst.st/12-actic/06-actic-theorems) an act of distinction is available to the person performing it; the formal comparison of a practice with its description requires a witness (122.T). [MSFS](https://github.com/gst-st/msfs/blob/main/paper-en/paper.tex) requires comparisons to respect composition before equivalence can be transported across realisations. For a psychological experiment this has a concrete consequence: translating the answers at rest does not validate the translation after distraction or after a delayed question.

A sharp counterexample is `noHiddenDecoder`: extend any nonempty system by an extra bit, keep it across every action and let no reading consult it. Even unlimited choice of finite probes cannot recover it. Calling the bit “experience” would change nothing about the experiment. This does not establish an unconscious double or imply that real experience is causally silent. It tells the researcher exactly what to add: a coupling to an independently measurable consequence, with a competing explanation for that consequence.

## Can the next question depend on the answer? {#adaptive}

Two people both say “I don't recall.” One later recognizes the word among alternatives. A shared report **now** says little about all **future** reports. To ask a sharper question, fix one reader, the permitted probes $u$, a deterministic update $T_u$ and the reading $b$. A preparation includes every trace that these operations can consult. Write $T_w$ for successive updates along a word, including the empty word.

**[T]** The following conditions are equivalent (`Access.blind_iff`).

1. For every finite word $w$, we have $b(T_w x)=b(T_w y)$.
2. Every terminating question tree with answers in the reading alphabet gives the same final answer from $x$ and $y$. At each node the reader either returns a function of the current reading or chooses a probe and a subtree using that reading.

The empty word gives equal current readings. Both runs therefore finish together or select the same probe $u$. Every remaining word after this step is a continuation of $u$, so the premise remains true for the two successors. Induction down the tree gives agreement even for a final answer in another alphabet. Conversely, run a fixed word and return the last reading. This tree is one of the allowed tests.

**Where inaccessibility transfers.** If two preparations need disjoint sets of correct decisions about the *original episode*, no such tree can always decide correctly (`Access.adaptive_block`). This covers a delayed interviewer, a written summary of the interview and any deterministic interpretation of that summary. A cue stored outside the agreed record, or a new intervention, changes the premise. Pairwise distinguishability also leaves open whether one interview can identify **every** preparation. An early question can erase another distinction. [A four-state example](/docs/core/foundations/feedback-and-identification) makes that difference explicit.

Pairwise distinguishability alone gives no procedure guaranteed to stop on every preparation. Imagine one probe that advances a clock. A display either stays dark forever or flashes once at an unknown integer time $n>0$. Every two distinct histories are separated by a finite wait. Yet any rule that announces “never” after $k$ dark steps is wrong on the history that flashes at $k+1$. A known upper bound on $n$ would change the answer.

### One preparation or several? {#panel}

Imagine an interview in which the first cue can change what will be recalled after the next cue. Testing each question on a fresh preparation gives a list of answers. Can one obtain that same list in **one** interview?

[T] Fix an ordered finite panel of nonempty probe words. After each reading the protocol may run a finite recovery word selected from that reading, including doing nothing. Write $H_L(s)$ for the readings of the questions in list $L$, each taken separately from $s$. Let $B_t(s)$ be the state after trial $t$ including recovery. The single run agrees with the separate trials for **every starting state and every suffix of the panel** exactly when, for each trial and its remaining list,

$$
H_L(B_t(s))=H_L(s)\qquad(\forall s).
$$

[T] The first reading is the same in both runs. Apply the assertion for the shorter list starting from $B_t(s)$. The remaining readings now agree precisely under the displayed equality. Induct from the empty list. This allows a trial to erase the very bit just recorded. Necessity uses the possibility of starting at each suffix. A single successful run from one preparation cannot justify it.

[T] The construction [`Panel.compile`](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryPanel.lean) runs the panel as a question tree. Supply a function returning a representative state for each attainable answer list, with arbitrary values elsewhere. Under the criterion, the panel can reproduce the terminal reading of **every** adaptive tree exactly when equal lists imply agreement on every probe word, including the empty word. Evaluate the tree on the representative and use `Access.blind_iff`. Conversely each fixed word is a tree. The result concerns terminal answers. It does not conserve intervention cost or the final physical state.

[T] Two bits start behind a blank display. Asking left shows the left bit and clears it. Asking right shows the right bit and clears both. Left then right works. Reversing the order loses the left bit. Change only the left command so it also erases both bits. All separate readings stay identical, yet no adaptive tree on one copy can even decide whether the bits differ. Whichever question is asked first, two inputs with opposite correct answers now give the same whole state. This is a deterministic counterexample. A study of recall would also have to control preparation differences and noise.

### A trace in a relation {#trace}

Let a mark be $m\in\{0,1\}$ and an independent, equally likely key be $k$. Record $r=m\oplus k$ and keep $k$ in a second register. For either mark the report alone is evenly split, and so is the key alone. A reader with both reconstructs $m=r\oplus k$. If only $r$ survives and every future operation uses that record alone, the preparations $(m,k)=(0,0)$ and $(1,1)$ are indistinguishable forever. The impossibility is conditional on losing access to the second register. Neither a null effect in one channel nor a successful joint decoder locates a subject of experience.

[Proposed test] Randomize the mapping from two physical targets to keys after presentation, and escrow the assignment separately. Score the stored keypress alone, the assignment alone, and the paired record against the physical target on held-out trials. Shuffle the assignments across trials as a control. The idealized prediction of chance performance from either component requires balanced targets, fresh independent assignments and faithful responding. Record omissions and inspect timing separately. Repeat with a question about the participant’s impression. Here the paired record identifies the answer they gave under that assignment. It supplies no independent ground truth for their impression.

[Proof of adaptive access and control](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/InquiryExperienceControl.lean) · [When registration permits safe feedback](/docs/applied/coherence-cybernetics/sensorimotor#selection)

## Who remembered the phase? {#phase-report}

[Pr] A person gets a hidden dial back to zero every time. They may remember where it stopped. They may also know only which pair of positions to try, while a circuit stops the dial on a match. The following experiment separates these contributions.

1. **Prepare the dial.** One pulse advances it by one position modulo five. On each trial draw a fresh starting position uniformly from one through four. Briefly show that position or an equally long independent random position, then mask it. Tell participants which kind of display to expect. Keep the dial hidden and the delay fixed. Draw a cue from one of the [three calibrated sensors](/docs/applied/coherence-cybernetics/sensorimotor#phase-information). Randomize the sensor independently of position and identify it to the participant. Keep the true position in a separate scoring register.
2. **Separate action from report.** Reveal the randomly assigned task only after the delay and cue. On action trials the participant commits to two distinct candidate pulse counts from one through four, in order. Each count is relative to the start. To reach a smaller count second, continue around the dial. On separate report trials ask for the initial position, then record confidence and how the display appeared. Randomize key assignments after the delay. Give no correctness feedback during testing.
3. **Change only the circuit.** Replay the same plan on identical copies. One stops at the first candidate. The other stops there on a match and otherwise continues to the second. For a control, copy the stop decision from an independent trial with the same cue and sensor. Hide intermediate signals, pad trial duration and score the actual final position independently. Check the apparatus first with a programmed receiver that tries the two most likely positions for each cue, the more likely one first.

**Predictions.** If only the cue informs the plan, the independent coin gives a success probability of $1/4$ with one check and at most $1/2$ with two. The control stop still selects just one candidate independently of the true position given the cue. With the exact pair cue, the programmed receiver goes from $1/2$ to $1$ by changing only the circuit. A perfect final score can therefore coexist with uncertainty about the initial position.

[H] Test the claim that the participant uses only the cue on action trials. With the coin, a reproducible gain above $1/4$ on the **first** choice for the informative display, exceeding the matched random display by a prespecified margin, challenges this claim. An advantage on the random display calls for an audit of timing, sequence prediction and unintended signals. Fix sample size, tolerances, missing-response rules and inference across participants before testing a fresh cohort. Compare position reports separately. A report may draw on a different trace. Even a reliable difference between action and report leaves the presence and quality of experience open.

## What did the observer keep? {#late-report}

[Pr] In the [three-station test](/docs/physics/gravity/emergent-geometry#triangle-forecast) a circuit with a stable bit can answer perfectly after the sensors go blank. The same success in a person admits several explanations. A listener might remember the signed interval between two clicks, retain only a decision about the origin, or rely on a response cue left by the apparatus.

Present the two events on distinguishable channels with a randomized common delay, calibrated channel latencies and independent masking. Fix perceptual discriminability on separate trials. After a blank interval randomly request the origin, a comparison with a newly supplied time interval, or a confidence report. Reveal the response mapping only then. Disable automatic stopping. Keep the experimenter's timestamps inaccessible to the listener.

[T] Use several distinguishable intervals within each origin. Balance two interval values within each origin on the comparison trials. Choose a reference strictly between them after the presentation, independently of which one occurred. A memory containing only the **true origin** then permits exactly chance performance on the comparison. A rule retaining the measured difference can answer correctly if both margins exceed the calibrated error. An imperfect binary decision can leak interval information through its error rate. Measure that dependence before using the chance prediction.

[H] Predict both tasks from independently measured sensory errors and delay-dependent recall. Test on held-out routes with the [sensor move and erasure controls](/docs/reference/falsifiability#arrival-test). Successful interval transfer beyond the prespecified origin-only prediction supports a more detailed usable record. If ordinary attention and memory explain the result, this experiment supplies no additional evidence for a theory of subjective experience.

## Remembering an event or acquiring a way of seeing? {#view-transfer}

Imagine that two rhythms sound identical to you. After working with one rhythm, you can tell them apart even on a different instrument. What did the exercise change? You may have held a sample for comparison, learned where to listen, or inferred which answer the experimenter expects.

[T] The [moving reader](/docs/applied/coherence-cybernetics/sensorimotor#moving-reader) separates two causal roles. Replacing the sample after learning leaves a selective response to a new occurrence. Replacing the reading head while leaving the sample intact restores the original blind spot if the search remains disabled. In this model the distinction depends on how the probe travels through the observer.

[Pr] For listeners, first measure baseline sensitivity independently. Randomize instrument, onset, intensity and response mapping. Match exposure time and feedback across active listening and playback of another participant's sequence. Use fresh recordings. Include a delay with interference, a test without feedback, a second contrast that was easy at baseline, and a separate report of what changed in experience. Specify the feature expected to transfer and the ordinary attention and memory models before collecting data.

A gain confined to the original recording supports an item-specific account. Improvement on fresh examples accompanied by loss on the other contrast is compatible with a shift of attention. Measuring both contrasts again after new training tests retention. Interference in a person does not certify erasure of a trace. This [device experiment](/docs/reference/falsifiability#moving-test) alone settles neither the human mechanism nor the presence of subjective experience.

### When silence looks like knowledge {#silence-transfer}

A listener can learn to name seven sounds by recognizing six and giving the remaining answer whenever nothing feels familiar. A perfect score on that list cannot tell us how the seventh sound was represented. The [hidden sector experiment](/docs/reference/falsifiability#hidden-trial) gives a precise model of this ambiguity.

[Pr] Reserve novel sounds and a response for an unfamiliar item from the start. Match duration, intensity and recording conditions. Test the original examples and new renditions after a delay, with confidence and a separate account of what the listener noticed. Check whether false recognition of new items concentrates on one learned answer. Compare against response bias and independently estimated sensory confusion. This protocol tests reliance on elimination. A particular error pattern alone cannot establish the quality of an experience.

### A better prediction or a narrower inquiry? {#learned-inquiry}

Suppose a listener makes fewer mistakes once free to select the next rhythm. Replay the old list in a concealed order, then let the listener choose again. Compare accuracy on the common list, the variety of choices and the listener's own account separately. In the [contact model](/docs/core/foundations/bond-genesis#crossed-inquiry) a record can predict every answer while the questions it generates shrink to a single point. This gives a control for selection effects. It leaves the quality of the experience open.

### Forgetting or a longer route to the same answer? {#retrieval-time}

A musician who learns a second fingering may hesitate on a familiar phrase. A single short test would count the hesitation as lost skill. In the [contact model](/docs/physics/gravity/emergent-geometry#program-distance) there is an exact example of preserved capability with slower access.

[Pr] Before practice, fix old and new phrases, a short deadline and a second, longer one. Balance presentation order and include a group with equally long practice on the original fingering. After a delay, test the first attempt without feedback. Record the first movement, completion time, errors and the player's description separately. Recovery at the longer deadline is compatible with delayed access. It also admits other explanations, including a change in speed versus accuracy. Test spontaneous choice of phrases separately from prompted recall. This comparison gives no direct evidence about subjective continuity or the physical encoding used by a person.

### The first urgent question after a pause {#urgent-recall}

[Pr] Teach two equally accurate routines. Match total practice, test cues and session duration. In one condition place a quiet interval before a final block of rapid switches. In the other, put the same interval after that block. Add a condition with the same delay filled by an unrelated task. Counterbalance order. On the first surprise cue vary the allowed response interval across trials. Collect the initial choice, its latency and a separate report of familiarity before feedback. Use fresh cue instances and a simple motor control.

The [contact instrument](/docs/reference/falsifiability#organization-trial) predicts a selective loss of immediate access after silence, with recovery at a longer allowance **without another teaching signal**. In a human study, matched slowing on the motor control or a difference that persists with ample time would count against this particular explanation. Many mechanisms could explain a timing difference. A report of familiarity can disagree with performance. The model derives neither that report nor a subjective experience from a route length.

### When the same event meets a changed observer {#observer-retune}

A repeated sound may be heard differently after a pause. Was it the sound, the listener's state, or the way the listener now probes the sound? The [return experiment](/docs/applied/coherence-cybernetics/sensorimotor#self-scan) separates a returning probe from a changed means of testing it. It suggests a control for human studies. Repeat the same recorded stimulus, check for a change in discrimination on new examples and independently ask about any felt change. The contact theorem predicts neither the report nor subjective experience.

### Learning how to listen {#listening-probe}

A musician may learn to play a short phrase before listening for a difference in resonance. The [contact model](/docs/core/foundations/bond-genesis#prepared-question) suggests separating three contributions. The instrument may respond differently after the phrase. The listener may remember the earlier sound. The listener may also have learned when to choose that phrase.

[Pr] Compare a listener choosing a preparation with another hearing the same sequence in the same order. Record the physical output. Include trials with the instrument reset between preparation and test, fresh instruments and tests of the old distinctions. Make the first test on a new instrument count before giving feedback. Score the choice of preparation, discrimination and the account of what was heard separately. A gain that survives a physical reset calls for an explanation beyond a changed state of the instrument. None of these scores alone identifies a subjective quality.

## What changes when a source remembers the value of an act? {#motive-access}

Two sources might say “that helped” and repeat the same act. One kept a trace of the difference in consequences. The other reconstructs the answer from the circumstances each time. How can we tell which one uses the trace?

[D] Take a [history with a single surviving line](../../core/foundations/continuation-goal#motive-selection). Its marker $b$ tells us which action preserved the reply. This is the sign of **the advantage of copying over conserving the reserve**. For instance, $b=0$ means that keeping the reserve helped more. Inferring an unpleasant sensation from that fact would be a mistake.

[T] After a pause suppose the controller sees only the trace and the current connector setting. The connector can exchange the outputs. Require a reply at every new contact where the same action remains decisive and preparation is feasible. A single controller can do this exactly when equal traces always call for the same action. Necessity holds even with a ready inscription, ruling out a missed deadline as an explanation. For sufficiency, read the action from the trace and translate it into the current connector code. This proves existence on reachable records. Computability of the reader on an arbitrary infinite carrier would require further justification.

In particular, let $c_0,c_1$ be the initial records and $F$ their free evolution. With the duration of the pause hidden the exact criterion is

$$
\forall i,j\ge 0,\qquad F^i(c_0)\ne F^j(c_1).
$$

Testing only at equal delays can be misleading. A bit that flips at every tick distinguishes the two histories at every common delay. One extra tick on one side defeats a reader without a clock. A two-state memory needs distinct initial records and must preserve both states. Larger memories can move along disjoint orbits. [Derivation from the action requirement](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveAccess.lean).

### Do the report and the decision use the same memory? {#motive-clamp}

Before interpreting a memory transplant, check whether movement can change the outcome at all. A [source with multiple carriers](../../core/foundations/internal-value#yardstick-period) can sometimes succeed with any transplanted sample. In this regime movement returns the writer to its starting position. One more attachment can expose the same error. This control separates an insensitive test from a missing internal record.

[P] The report and the motor command each have two possible sources in the model. They can read the trace under test or recover the same marker from a separate record of the history. All four circuits agree in ordinary trials under both output assignments.

[T] Replace only the trace with its opposite while keeping history and contact fixed. On a feasible decisive trial, a change in the report detects the report's dependence on the trace. Loss of the reply detects the command's dependence. All four combinations are possible. When only the report changes, the source can describe something that does not guide its action. When only the action changes, the report misses a real influence of memory. [Proof for these circuits](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveBridge.lean).

### How much can we learn about the experience itself? {#motive-feeling}

“I would do that again” and “I enjoyed it” answer different questions. Even a common causal trace for report and action leaves open why anything is felt. We can say exactly what first-person evidence would add.

[P] Restrict attention to episodes **assumed** to have one of two felt polarities. This model leaves mixed, neutral and absent experience unclassified. Assume reliable comparisons of “same polarity” and “opposite polarity”. Record them as edges $d=0$ and $d=1$. An anchor supplies an episode's sign independently of these comparisons. Treating a person's statement as such an anchor requires a further assumption linking the report to experience.

[T] For signs $v_i$ each comparison gives $v_i\oplus v_j=d_{ij}$. A finite network admits a consistent labelling exactly under two conditions. Every closed walk has an even number of changes. Every path between anchors has parity compatible with their signs. In each unanchored component all signs can then be reversed together. This exhausts the remaining freedom. One independent anchor in each such component is necessary and sufficient to identify all signs. [Classification](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotiveAnchor.lean).

**A fresh comparison can be predictable even when neither absolute sign is known.** If episodes one and two are opposite and two and three are also opposite, one and three must agree. In general, with consistent records, a withheld comparison is determined exactly when a path connects the episodes or both components have anchors. Otherwise either answer fits every record. [Exact criterion](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActicaMotivePrediction.lean).

Even granting that all comparisons of experience exactly track differences between reports leaves a global inversion without an anchor. If further physical transitions depend entirely on accessible state and action, equal accessible states will also remain indistinguishable under adaptive probes. [Verum](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/ActionMotive.vr) checks this conditional argument. It does not establish that experience is causally inert. Testing a different link requires a hypothesis that changes an accessible outcome on at least one probe. [Separating the tests](../../reference/falsifiability#motive-trial).

## What survives a change of vocabulary {#translation}

Take two catalogues describing the **same episodes**. Each name has a recorded example. Suppose two episodes receive the same name in the first catalogue exactly when they receive the same name in the second. Then there is one and only one translation compatible with all the paired examples; its inverse exists. To translate a name, take its example and read the other catalogue. The agreement condition makes the result independent of which example was selected (`sameDistinctions`). A single pair grouped together on one side and distinguished on the other refutes exact translation.

This recovers the *pattern of distinctions*. Swapping both colour names preserves every same/different judgement. An independent common stimulus can anchor names to stimuli; it does not certify that two people feel the same quality. Comparisons between contemplative traditions therefore require common tasks and exemplars, including mixed or ambiguous episodes. Agreement in a finite sample supports a sampled correspondence, not equality of all possible experience.

For three vocabularies there is also a check on transfer. Learn A→B, B→C and A→C on separate training records; freeze all maps. On each new episode compare the direct and indirect C names and independently record the actual A, B and C names. Every disagreement of the two routes requires at least one of the three translations to be wrong on that episode. So the number of route disagreements is at most the sum of their error counts (`transferTriangle`), even if the errors are dependent. Conversely, eight route disagreements and at most two errors on each of the first two edges force **at least four** direct A→C errors on the same episodes. Perfect route agreement alone proves no accuracy: two routes can agree on the same wrong name. This tests transfer of distinctions, not the presence of experience.

## Which problem is being solved? {#questions}

| Question | Evidence the programme can seek | What remains open |
|---|---|---|
| What a person can distinguish | Repeated comparisons with new examples, new response assignments and held-out interventions | Whether an inaccessible quality has changed |
| How experience persists through time | Immediate and delayed probes with attention and memory rivals | A chain of matching reports does not establish identity of the subject |
| Whether parts form one subject | Manipulate coupling while matching local responses; test whether joint predictions transfer | Joint information alone does not count subjects |
| Whether a machine feels | Apply the same intervention and decoder tests, including failure controls | Even a perfect learned decoder certifies the tested capacity; identifying this with feeling requires a further bridge |
| Why there is experience at all | State the proposed bridge and the independent difference it predicts | Neither an operational quotient nor a threshold in a seven-dimensional register entails existence of experience |

The [recovery test](/docs/core/foundations/origin-of-need#test) separates a reported order from its intensity scale. Two scales can agree on every comparison and on every intensity up to a chosen boundary, then differ beyond it.

## A test where the answers can differ {#experiment}

Use two gratings moving in opposite directions, one to each eye. Before the test, calibrate an eye-movement decoder on unambiguous physical alternations in a separate block. Fix the time window, minimum detectable effect, calibration error allowance, missing-data rule and exclusion criteria before opening the rivalry data.

Randomly cue attention towards one grating or give a neutral cue. During the fixed interval record gaze, without requesting an action. Only afterwards randomly reveal which button corresponds to which direction and request the last dominant direction; offer a mixed/undecided response. Include replay trials with the same cues and late key assignments. Train and test on separate blocks and use participants, not individual gaze samples, as the independent replication units.

Define one signed contrast for both predictions. Score pre-key gaze towards the cued grating (towards a randomly assigned target on neutral trials); in each presentation mode subtract the neutral mean from the cued mean. Let $\Delta$ be this effect during rivalry minus the matched effect during replay. The **response-only model** allows a bias in the later answer but requires $|\Delta|\le\varepsilon$. The **specified sensory-selection rival** requires $\Delta\ge\delta>\varepsilon$. Fix both bounds independently before testing: the tolerance applies to the difference of effects, including uncertainty of both terms. A change in button reports alone cannot select the sensory model. A replicated shift outside tolerance rejects the response-only model as specified; gaze-specific attention, motor and calibration-transfer alternatives still require separate controls. Intervals spanning both predictions are inconclusive. Neither outcome measures the presence of feeling directly. This is a proposed experiment, not a result obtained on people.

Eye movements and pupil size have already been compared with active reports in [binocular rivalry](https://pubmed.ncbi.nlm.nih.gov/24478356/). That work supplies feasible readouts; it does not validate this contrast. The [practice comparison](/docs/consciousness/empirical/practice-models) addresses a different rival: whether what looks like a newly gained distinction can instead be explained by retention of the last question.

Proofs: [access and translation](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/PhenomenalAccess.lean), [application to the Autogeny dynamics](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/ActionAccess.lean), [native control cases](https://github.com/gst-st/uhm/blob/main/verification/operational-reconstruction/network/AccessControls.vr).
