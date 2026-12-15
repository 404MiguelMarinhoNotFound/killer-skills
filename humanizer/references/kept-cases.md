# Kept cases

Each entry is a real sighting from a reference article. **Kept** entries pass the section's **Keep when** line in SKILL.md and stay in a rewrite. **Default** entries fail it and get edited, even though a person wrote them. Quotes are exact; line numbers point into the files in this folder.

## §1 Not X but Y

**Kept.** `ebert-great-movie-the-godfather.md` line 19
> the favor is not violence (as in a conventional movie) but Don Vito’s desire to spare his wife the sight of their son’s maimed body.
Passes because: the parenthesis names the convention being rejected, and both halves are facts of the plot.

**Kept.** `bamw-2010/05-the-cost-conundrum.md` line 115
> not because I thought the executives were being evasive but because they weren’t being evasive
Passes because: the previous pages made the executives look evasive, so the rejected half appears earlier in the text.

**Kept.** `jobs-thoughts-on-flash-2010.md` line 9
> Adobe claims that we are a closed system, and that Flash is open, but in fact the opposite is true.
Passes because: the rejected half is attributed to a named party, Adobe.

**Default.** `wsj-two-young-men-letter-1974.md` line 21
> It isn't a native intelligence or talent or dedication.
Fails because: nothing in the letter claimed it was; the rejected half exists only to make the answer sound larger.

## §2 One-line closers and dramatic fragments

**Kept.** `spolsky-things-you-should-never-do-part-1-2000.md` line 15
> They decided to rewrite the code from scratch.
Passes because: it adds the fact the paragraph before it set up, the mistake itself.

**Kept.** `ebert-great-movie-the-godfather.md` line 9
> No women trapped into prostitution. No lives wrecked by gambling. No victims of theft, fraud or protection rackets.
Passes because: each fragment names a separate piece of evidence for the claim before it, that the film shows no civilian victims.

**Kept.** `bamw-2010/20-trial-by-fire.md` line 127
> The fire does not lie.
Passes because: it is quoted speech, and the next section answers it.

**Default.** `wsj-two-young-men-letter-1974.md` line 55
> Knowledge. Useful knowledge. And its application.
Fails because: the fragments restate the letter's thesis and add no evidence.

**Default.** `bamw-2010/22-and-yet.md` line 47
> This is my city.
Fails because: it names what the scene before it already showed.

## §3 Sayings that sound deep

**Kept.** `spolsky-things-you-should-never-do-part-1-2000.md` line 23
> It’s harder to read code than to write it.
Passes because: the next sentence cashes it with a concrete case, everyone's private string-splitting function.

**Kept.** `ebert-great-movie-citizen-kane.md` line 27
> A man always seems the same size to himself, because he does not stand where we stand to look at him.
Passes because: it interprets the window shot described in the sentences just before it.

**Kept.** `bamw-2010/05-the-cost-conundrum.md` line 119
> The most expensive piece of medical equipment, as the saying goes, is a doctor’s pen.
Passes because: the writer labels it as a saying.

**Default.** `fox-death-becomes-her-nyt-obituaries.md` line 515
> With his death, an era passes.
Fails because: no concrete case cashes it in the same or the next sentence.

**Default.** `bamw-2010/12-in-defense-of-tourism.md` line 27
> what politician is to politics, tourist is to tourism.
Fails because: the equation is a tautology with no particular on either side.

## §4 Staged run-up before the point

**Kept.** `spolsky-things-you-should-never-do-part-1-2000.md` line 21
> And here is the interesting observation: they are probably wrong.
Passes because: the words after the colon state a reversal of what came before.

**Kept.** `buffett-2008-shareholder-letter.md` line 349
> And here’s the punch line: About 77% of this business was on bonds that were already insured, largely by the three aforementioned monolines.
Passes because: the words after the run-up state a number that reverses the offer just described.

**Default.** `jobs-thoughts-on-flash-2010.md` line 9
> Let me explain.
Fails because: what follows names a topic ("First, there's Open"), not a claim.

**Default.** `bamw-2010/22-and-yet.md` line 145
> Look, we’re the first to say we’ve got problems.
Fails because: the candor is staged before a routine admission.

## §5 Arguing with no one

**Kept.** `bamw-2010/05-the-cost-conundrum.md` line 101
> Such an arrangement can make physician investors rich. But it can’t be the whole explanation.
Passes because: the option is a named institution, the physician-owned hospital, and it stays in the essay as a partial cause.

## §6 Forced triads

**Kept.** `bamw-2010/05-the-cost-conundrum.md` line 79
> survival, their ability to function, or satisfaction with the care they received
Passes because: the three items are a fixed real set, the endpoints of the study.

**Kept.** `fox-death-becomes-her-nyt-obituaries.md` line 615
> Roundly praised, intermittently censored and occasionally eaten
Passes because: the last item breaks the pattern on purpose.

**Kept.** `bamw-2010/02-still-life.md` line 51
> a bake sale, a benefit basketball game, a bowl-a-thon, a fifties dance, and even a paper drive conducted by the Ecology Club.
Passes because: the items are different kinds of thing, and there are five because there were five.

**Default.** `ebert-great-movie-the-godfather.md` line 11
> That is its secret, its charm, its spell
Fails because: the three items are near synonyms.

**Default.** `wsj-two-young-men-letter-1974.md` line 59
> always interesting, always reliable, and always useful
Fails because: the items are interchangeable praise.

## §7 Repeated sentence openings

**Kept.** `spolsky-things-you-should-never-do-part-1-2000.md` line 45
> You are throwing away your market leadership. You are giving a gift of two or three years to your competitors
Passes because: each sentence raises the stakes with a different cost.

**Kept.** `bamw-2010/18-top-ten-state-fair-joys.md` line 43
> You disembark. You look like a man who could not contain his excitement.
Passes because: each sentence moves time forward.

**Default.** `bamw-2010/22-and-yet.md` line 51
> And yet...
Fails because: the refrain resets each section without doing new work.

## §9 Stacked qualifiers

**Kept.** `buffett-2008-shareholder-letter.md` line 80
> Their precise nature is anyone’s guess, though one likely consequence is an onslaught of inflation.
Passes because: each qualifier marks a separate limit: the unknown and the likely.

**Kept.** `bamw-2010/01-the-deadly-choices-at-memorial.md` line 27
> A number of these patients were extremely ill and might not have survived the evacuation. Several were almost certainly not near death when they were injected
Passes because: each qualifier marks what the medical record can and cannot show.

## §11 Passive voice and missing subjects

**Kept.** `bamw-2010/01-the-deadly-choices-at-memorial.md` line 27
> it appears that at least seventeen patients were injected with morphine or the sedative midazolam, or both
Passes because: who gave the injections is the disputed question of the article.

**Kept.** `bamw-2010/06-a-death-in-texas.md` line 55
> local oversight of finances is rare, and the condition of prisoners is often ignored.
Passes because: the text's point is that no one is accountable.

## §12 Overused AI words

**Kept.** `fox-death-becomes-her-nyt-obituaries.md` line 437
> The legacy of that research now extends far beyond the telephone
Passes because: the same sentence goes on to name where the research ended up.

**Kept.** `bamw-2010/14-theres-a-sucker-born-every-minute.md` line 35
> in hindsight, a more pivotal movie than it appeared to be at the time.
Passes because: the sentence names the film and the claim is specific to its later influence.

**Default.** `bamw-2010/22-and-yet.md` line 121
> Against this awful tapestry, in an economic crisis, in the darkest of days, came the 2008 season.
Fails because: "tapestry" stands in for facts the sentence does not give.

**Default.** `bamw-2010/20-trial-by-fire.md` line 299
> one of the most pivotal in the history of arson investigation.
Fails because: the word stands in for the experiment the next paragraphs describe.

## §13 Inflated significance

**Kept.** `buffett-2008-shareholder-letter.md` line 86
> America’s best days lie ahead.
Passes because: it is a hope the writer states as his own, in a letter.

**Kept.** `bamw-2010/05-the-cost-conundrum.md` line 221
> McAllen won’t be an outlier. It will be our future.
Passes because: the consequence rests on three reported cases earlier in the text.

**Kept.** `fox-death-becomes-her-nyt-obituaries.md` line 903
> “I’m going to have to find somebody that can produce goose bumps.”
Passes because: the ending is a quotation.

**Default.** `bamw-2010/04-the-last-abortion-doctor.md` line 479
> a love too sad for sermons, too personal for headlines, a private benediction, the abortionist’s reward
Fails because: the ending is significance with no fact under it.

**Default.** `lewis-wall-street-on-the-tundra-2009.md` line 189
> the Icelandic female will have a great deal more to say about the actual one.
Fails because: a future claim with no mechanism in the text.

## §17 Borrowed authority

**Kept.** `bamw-2010/01-the-deadly-choices-at-memorial.md` line 169
> Pou, through her lawyer, Richard Simmons Jr., denied mentioning “lethal doses.”
Passes because: it gives a name, the channel, and what was said.

**Kept.** `bamw-2010/03-marc-dreiers-crime-of-destiny.md` line 141
> “These were major pieces of art,” recalls one client.
Passes because: the unnamed source comes with a role and their words.

**Kept.** `bamw-2010/20-trial-by-fire.md` line 191
> In 1995, three years after Willingham’s trial, Grigson was expelled from the American Psychiatric Association for violating ethics.
Passes because: the credential bears on how far to trust his finding.

**Default.** `bamw-2010/06-a-death-in-texas.md` line 97
> Legal scholars have taken to calling this increasing merger of criminal and immigration law
Fails because: the scholars are unnamed and have no role beyond vouching.

## §23 Knowledge-limit disclaimers and guesses

**Kept.** `fox-death-becomes-her-nyt-obituaries.md` line 883
> Whether it was actually flyable is unknown.
Passes because: the gap is one plain fact about the subject.

**Kept.** `bamw-2010/01-the-deadly-choices-at-memorial.md` line 31
> The full details of what Pou did, and why, may never be known.
Passes because: the gap is stated about the subject, not about the writer's sources.

**Kept.** `bamw-2010/03-marc-dreiers-crime-of-destiny.md` line 167
> Kovachev did not respond to requests for comment
Passes because: the source says someone declined to comment, and the text says so.

**Default.** `bamw-2010/03-marc-dreiers-crime-of-destiny.md` line 81
> Dreier won’t say it, but in some inescapable way he found the fiery fall of the Twin Towers a metaphor for his career
Fails because: it fills a gap in the record with a guess about what he thought.

## §25 Writing about the document instead of its subject

**Kept.** `bamw-2010/01-the-deadly-choices-at-memorial.md` line 163
> What follows is based on the recollections of others
Passes because: it tells the reader whose recollection the account rests on.

**Kept.** `ebert-great-movie-the-godfather.md` line 31
> My argument is taking this form because I want to point out how cleverly Coppola structures his film
Passes because: it tells the reader why the review reads as a defense, which changes how to take it.
