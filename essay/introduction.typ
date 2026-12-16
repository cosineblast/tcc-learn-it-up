
#import "stuff.typ": critical, todo

/*
# Introdução

## DDR e PIU
### O que são
- DDR: 1998
- PIU: 1999

### Diferenças
- 5 teclas
- culturas de charts
- janelas de tempo

### Charts
- stepmania
- stepf1 stepp1+ .ssc .sm


*/
The goal of this section is to familiarize the reader with the games studied by this project.

DanceDanceRevolution (DDR) is a rhythm game published by the Japanese company Konami
in the year 1998 in Japan and 1999 in United States and Europe.
Pump it Up (PIU) is made by the South Korean company Andamiro,
and was released in 1999 in South Korea and 2001 for the rest of the world.

Both games consist of pressing arrow-shaped buttons on a dance floor, according to
arrows being displayed on the game's screen, in synchronization to music playing in the background.
The arrows appear from the bottom of the screen, and scroll up until they reach a fixed panel of arrows known as the receptors.
When the arrows reach these receptors, the player is expected to press the buttons labeled with the corresponding arrows, and then
receive a judgement based on the time accuracy of their step, such as "Perfect", "Great" or "Miss".
The arrows in a level are typically placed according to the rhythm of the music currently playing, both in their timing and arrow sequence.
The set of arrows that play in a level is known as a _chart_, and the process of creating one for a given song is known as _charting_.
Both games provide dozens of songs to play, with each song providing multiple charts of varying difficulty.
@two_ddr and @two_piu show images of people playing both games.


#figure(
  image("two_ddr.jpg", width: 50%),
  caption: [Two people playing DanceDanceRevolution],
  alt: "Image of two people playing on a DanceDanceRevolution arcade machine."
) <two_ddr>

#figure(
  image("two_piu.jpg", width: 50%),
  caption: [Two people playing Pump it Up],
  alt: "Image of two people playing on a Pump it Up arcade machine."
) <two_piu>

Although very similar, there are important differences between these two games,
the main one being the dancing pad layout:
DDR uses four arrows (left, down, up, right) whereas PIU uses five (down left, up left, center, up right, down right), with DDR's pad arrows
being square shaped and placed in the cardinal corners of a 3x3 grid of squares,
while in Pump it Up only the center key is a square, and the corner arrows are more vertical rectangles.
@ddr_pad and @piu_pad show images of pads of both games.

#grid(
  columns: (1fr, 1fr),
  rows: (1fr),
  [
    #figure(
      image("ddr_pad.png", width: 80%),
      caption: [Dance Dance Revolution dance pad.]
    ) <piu_pad>
  ],
  [
  #figure(
    image("piu_pad.jpg", width: 80%),
    caption: [Image of a Pump it Up dance pad.]
  ) <ddr_pad>
  ]
)

This layout difference results in a different "culture" of charts, with Pump it Up having a greater variety of technical arrow patterns,
while DDR focuses on fast streams of notes, having a stricter time window for steps.

Another important difference between these games is regarding "holds", which are long arrows that
indicate that the player should hold the button associated with the arrow for a longer period of time.
In DDR, the player must press the button when
the top of the arrow hits the receptor. Releasing it
before the bottom of the arrow hits the receptor
counts as a single miss.
In PIU, the hold arrow counts as multiple arrows 
that are scored continuously as
the player holds the step during the long arrow.
Because of this, hold arrows are of greater importance in PIU, and missing them has
a greater impact on the final score. In some cases, this mechanic allows the player to quickly
release the hold step and press it again, if done during the interval between
two scoring ticks of the hold arrow. Many charts take this mechanic deliberately into consideration.

Another difference is that unlike DDR, PIU
does not require the player to hit the button when the hold arrow hits
the receptor, it is ok if the player is already holding the arrow button
before the hold arrow arrives.
This allows for some charts to add cosmetic streams of fast hold notes, that effectively
count as a single hold note.

#figure(
  image("hold.png", width: 50%),
  caption: [Pump it Up chart segment with hold arrow.],
  alt: "Image of Pump it Up chart playthrough with a hold arrow being pressed in the top left key and two normal steps to arrive.in the center"
) <chart_hold>

The color of steps also has different semantics between these games. In DanceDanceRevolution, the colors of steps are defined according to the relative position of steps with regard to the song's beats, and serve as visual hints for timing. In Pump it Up, this is not the case, and the colors of arrows only depend on the arrow direction, serving as visual hints for what keys to press.

Although both games received ports to consoles such as PlayStation 2, these games
are mostly played on arcade machines, or on personal computers through the
dance rhythm game emulator StepMania and its forks.

Despite being simple games, they can present enjoyable challenges for players of all skill levels.
Charts have a wide range of difficulties. In DDR, charts are primarily rated as Beginner, Easy, Medium, Hard and Challenge, whereas
Pump it Up mainly uses a numeric score for chart difficulty, usually ranging from 1 to 25.
#footnote[Both Pump it Up and DanceDanceRevolution provide both numeric difficulties and difficulty labels for charts, but Pump it Up difficulty labels are optional in chart information, and only available to a small fraction of songs.]
The difficulty affects both the frequency of steps in a chart, with harder levels having more steps,
as well as the sequence of steps, with higher levels having more complex patterns.

Pump it Up has three primary difficulty categories, Single, Double and Co-op.
Single is the standard gameplay mode, whereas in Double charts, 
the user plays using two dancing pads at once. Co-op is similar to Double, but in Co-op, two
players play simultaneously, with the arrows containing visual indications 
for the player meant to press them.
The difficulty of each single chart is an integer rating number ranging from S1 to S25 where "S" stands for "Single".

== Motivation

Although Pump it Up has a wide variety of songs, users often desire to play
songs that are not available in Pump. Players are often interested in playing songs of musical
genres  that are not available in the main game series, (which limits itself mostly to classical, K-POP and electronic music),
or songs of genres that are covered by Pump it Up, but are not available in the game, partly due to copyright licensing.

Players who own a Pump it Up or DanceDanceRevolution pad can build their own charts for songs by using
software such as #link("https://github.com/uvcat7/ArrowVortex")[ArrowVortex],
but this is a complex process, that requires both considerable amounts of time and expertise in the game, to build fun and coherent charts.
On top of that, considering DDR is more famous overall than Pump it Up, fan-made DDR charts are more easily accessible online.

There are already multiple papers that study the development of machine learning models for the generation of DanceDanceRevolution charts,
namely DanceDanceConvolution @ddc (DDC), DanceDanceConvLSTM @ddcl (DDCL) and
Yi2023 @yi2023, but to our knowledge, there have been no academic studies that cover machine learning generation of Pump it Up charts.

Our primary goal is to compare existing methodology in generative charting for Pump it Up, and to build the best publicly available Pump it Up chart generator.
We aim to implement a Pump it Up reproduction of the paper DanceDanceConvolution (DDC) and discuss the applicability of other work such as DanceDanceConvLSTM (DDCL). 

== Text Structure

This work is divided into four chapters:
- Chapter 1 is this introduction, which explains the context, motivation and goals of this project.
- Chapter 2 explains the machine learning, audio processing and musical foundations used in this work.
- Chapter 3 explains our data, methodology, models and training routines.
- Chapter 4 presents the results obtained in this project, with model metrics, discussion on charts and suggestions for future work.

== Artificial Intelligence Usage

This work contains absolutely no content generated by bias automation / artificial intelligence engines, neither in images, code nor text. Generative artificial intelligence in this project was used exclusively for text search purposes, specifically:
- Looking up information in the open source codebases of DDC and DDCL.
- Identifying bugs and issues in our source code.
- Identifying orthographic and grammatical mistakes in this text.
