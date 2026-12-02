
#import "stuff.typ": critical, todo, discuss

/*
# Desenvolvimento
- Objetivo: replicar DDC, DDCL, expandir
- Implementar gerador de cahrts (incluir PIUCENTER)

## Data
- Dataset: phoenix, resistance simfiles
- mirroring horizontal/vertical

## Métodologia: Extração de steps e áudio
- parsing: msdparser
- essentia
- stft - 3 janelas /canais: Nx80x3

## Métodologia: Implementação de DDC
- Placement e selection

### Placement/onset: cnn e lstm
- Explicação da estrutura do modelo, CNN, CNN+LSTM
- shuffling do dataset
- binary search

- padding out of bounds com minimo
- adam lr = 0.001, lambda = 0.0001
- dificuldade: 1..25
- performance: ok

### Selection: LSTM
- bag-of-arrows, one-hot
- delta time
*/


The final goal of this project is to implement a training program that takes 
Pump it Up chart and audio files, and outputs a trained model, and to implement
an inference program that, using the trained model, receives an audio file as input, 
and outputs a Pump it Up chart that is coherent with the input music.
This chapter outlines the data processing, network architecture,
and training methodology used in this work.

== Data

This section describes the dataset used in this work.

In this work, we use the Pump it Up Phoenix (2024) as the primary subject dataset,
provided by the Resistance Simfiles project.
We will only address the problem of generating Single charts,
leaving Double and Co-op charts for future work.
The statistics mentioned in this work
for this dataset is after chart filtering is applied, therefore it
only considers Single charts, and excludes charts
in the following Pump it Up chart categories: UCS
#footnote[UCS, short for User Custom Steps, is a category of unofficial Pump it Up charts produced by Pump it Up fans and usually available in the Pump it Up online services. We only use original charts in this work.]
, Remix, Short Cut and Full Song.

Considering the charts used in this dataset, it contains 623 charts in 132 songs, from 100 different artists,
over the genres ORIGINAL, "WORLD MUSIC" and K-POP. The vast majority of steps (75%)
consist of a single step arrow.

#figure(
  table(
    columns: (1fr, 1fr),
    align: center + horizon,
    inset: 10pt,
    table.header(
      [*Statistic*], [*Phoenix Dataset*]
    ),

    [Number of song artists], [100],
    [Number of step authors], [14],
    [Song count], [132],
    [Chart count], [623],
    [Genres], [ORIGINAL, WORLD MUSIC, K-POP],
    [Total step count], [300811],
    [Normal step rate], [75.87 %],
    [Jump step rate], [8.63 %],
    [Hold step rate], [15.48 %],
  ),
  caption: [Statistics of the Phoenix dataset]
)

== StepFile Parsing 

The first task in this project is to process the `.ssc` files, into a more detailed format
suitable to data analysis and training.
First, parsing is done in python to retrieve relevant stepfile attributes, and filter unecessary charts.
Then, we process the stepfile into what is known as a refined stepfile,
containing additional information extracted from the charts,
such as the relative time (in beats) of each note,
and the absolute time (in seconds) of each note.
These refined stepfiles are then stored in a `data/parsed` directory, later used
in analysis and training.
An auxiliary testing utility was developed to play the song alongside the
chart steps from the refined files for manual inspection of chart timing.

An important type of charting filtering implemented by the processing program,
is removing charts that contain certain types of gimmicks. Gimmicks, are visual
quirks added to charts in order to make the gameplay more interesting or challenging.
They include slowing down and speeding up arrows,
stopping arrows in the middle of the screen,
arrows that disappear when approaching the receptors,
and teleporting arrows. In this work, charts containing most kinds of
gimmicks are filtered out, and the only gimmicks allowed are the scroll and speed gimmicks.
That is not a huge problem in our instance, because the most recent Pump it Up editions
(Phoenix) have very few instances of the filtered out gimmicks, with only around
3.69% of charts being left out by this. 

The conversion of beat time to second time used in the refined stepfiles is
done using an algorithm based on the one used in DDC. It first computes the
duration of the BPM sections of the BPMs list of from the chart, and then
uses those intervals to find the amount of time in seconds before the each note.
This is equivalent to computing the harmonic mean of the BPMs list of the song weighted by the durations of the segments,
and diving the current note's beat by that value to obtain the absolute time of the note.

Additionally, in the chart processing phase, we also enhance the dataset by adding
mirrored versions of the charts. In the original DDC, paper, mirroring is applied
both vertically and horizontally. In this work, we only apply horizontal mirroring, because
the coherence of charts changes significantly at higher difficulties if vertical
mirroring is applied, since the bottom and up arrows don't have the same chart
semantics (for instance, they involve different muscles to be pressed).

#discuss[Perhaps we should try with vertical mirroring for lower difficulties to improve the dataset.]

== Audio Representation

Regarding audio processing, we use the same audio representation methodology of DDC and DDCL.

The audio processing pipeline takes in audio files in a sampling rate of 44.1kHz,
and stereo format (left and right channels).
The stereo channels are averaged into a single audio channel (mono) before processing.
The audio is segmented into short windows, and a Fast Fourier Transform is applied to each window,
in order to figure out the most prevalent frequencies in each instant of the song. This is known
as Short-time Fourier transform, and the result of this operation is known a spectrogram.
For each window, 80 frequencies are sampled from the resulting fourier transform, distributed
according to the mel scale.
This is done three times, with three different window sizes of 23ms, 46ms and 93ms, advanced by a stride of 10ms.
The justification for using multiple window sizes is that frequency analysis on different timescales
can better represent different kinds of musical features. @Hamel2012

This whole processing is done using the ESSENTIA @essentia library, and the final
result for a song is a $N times 80 times 3$ vector, where $N$ is the length of the song
in tens of milliseconds, 80 is the number of frequencies used, and 3 is the number of channels / window sizes.
Additionally, the audio features are all normalized to have mean of zero and standard deviation of 1
across each song.

== Model Description

The primary inspiration for the model architecture of this work is DanceDanceConvolution, but improvements reported by DanceDanceConvLSTM are also used as input for the model experiments in this work.
An honorable mention, is the paper _Beat-Aligned Spectrogram-to-Sequence Generation of Rhythm-Game Charts_, @yi2023 which is considered to be out of scope,
since it involves pre-training on charts from another rhythm game osu!mania.

We follow the standard methodology of the reference papers and divide chart generation into
two separate tasks. The _step placement_ task consists of identifying the instants
of the music in which the occurance of a step is suitable.
Models implementing this task receive the audio representation of a portion of the
song, alongside intended difficulty information, and return information about
the times to place steps with regard to the given segment.
In this work, step placement models are also known as _onset models_.

After step placement has been executed, the _step selection_ task consists of
determining the sequence of arrows to be assigned to each step placed for the song.
Models implementing this task have access to the previously generated steps,
and time-related information of the current step regarding adjacent ones.

== Step Placement

Previous work on chart generation for rhythm games uses one of two
distinct strategies for step placement. Frame step placement consists of analyzing
the context around each frame of the song in order to determine whether a step
should happen there. Beat step placement consists of segmenting the song into beats and
analyzing each beat, to determine the step placement offsets regarding the target beat.
The DDC paper uses frame step placement, but later work such as DDCL and Yi2023 @yi2023
report better results with beat step placement.

From the perspective of a rhythm game player, it makes more sense to use beat step placement, since in traditional manual charting, arrows are not placed absolutely by the charter, but instead placed at specific fractions of the chart beats (i.e 4th notes, 8th notes, 16th notes), and which are adjusted to match the song beats and BPM, so the arrows cannot be narrowly misaligned. #footnote[Ideally.]
Frame step placement allows for the model to miss the right times for steps by a few tens of milliseconds, which reduces the precision of the chart and makes gameplay more frustrating.

In order to use beat step placement, it is necessary to have accurate BPM information of the song to be charted. Although the dataset used in this work contains correct absolute timing of the arrows, it does not provide accurate BPM information of Pump it Up songs. The vast majority of songs have BPMs information in their charts that
does not accurately reflect the actual BPM of the songs, with reported average BPMs several times lower than the real BPMs, and some charts sections reporting BPMs in the thousands. Therefore, in this work, we use per frame step placement, like in the original DDC paper.

@bpm_ratio shows a histogram of the ratios the between
real song BPMs and the average BPM in the charts of the dataset.
Most charts have verage BPMs four to five times smaller than the real song BPMs, yet there are over 120 charts containing segments with extreme BPMs above 900. Chapter 4 includes discussions on the causes and possible mitigations of this phenomenon.

#figure(
  image("bpm_ratio.png", width: 70%),
  caption: [Histogram of the ratios between real BPMs and average reported BPMs in charts.]
) <bpm_ratio>

The step placement models receive as input the target frame, along with a context of 7 frames before and after it, as a $(15 times 80 times 3)$ vector. It also receives a one-hot encoded vector of the intended chart difficulty, which ranges from $1$ to $25$. The model outputs a single sigmoid unit value determining its confidence that there should be a step in the target frame.
The features of out of bound context frames are set to their minimum values across the
entire song.

Two different step placement model architectures were developed, a pure CNN network and
a CNN-LSTM network.

The CNN network starts with two convolutional layers, the first having 10 kernels of $7 times 3$ (time, frequency) and max pooling, and the second layer having 20 kernels of $3 times 3$ and max pooling. Both kernels use ReLu for activation before max pooling, and use max pooling with a $1 times 3$ window.

It then passes this output alongside the 25 element one-hot difficulty vector into a feedfoward network. The first layer has 256 units, and the second 128 units, followed by a projection into a single sigmoid unit settling the output of the model. Both layers
of the feedfoward network use ReLu activation followed by a dropout of 50%.

The goal of the convolutional layer is to learn spatially aware patterns from the
data, before passing it down to the feedfoward network for inference.

The CNN-LSTM step placement network is very similar to the pure CNN network. It starts with the same initial convolutional layers, with the addition of a linear projection layer with 200 units. This is followed by a 2 layer LSTM cell with hidden size and input size of 200. The hidden state output from the LSTM is then fed to a feedfoward network, in the same fashion as the CNN network. The LSTM layers also each have a dropout of 50% in the input-output.

// #todo[confirm torch LSTM dropout really does this.]
// #todo[link to LSTM dropout paper.]

The LSTM @lstm2 recurrence allows the model to use information from previous step placements in order to decide the placement for the current frame, allowing the model to take the relationship of the current frame with the previous frames into consideration. The architecture is illustrated in @onset_diagram.

  #figure(
    image("onset_diagram.png", width: 25%),
    caption: [Diagram of the CNN-LSTM step placement architecture]
  ) <onset_diagram>



=== Training methodology

The original DDC and DDCL papers did not organize the training procedure into epochs covering the entire dataset. Instead, they sampled random sequences from the dataset until the trained model achieved saturating performance in a SGD fashion. This strategy does not guarantee that frames will be properly visited in general by the training routine. In its source code commentaries, DDC acknowledges this: 

#quote(attribution: [`learn/chart.py`, Dance Dance Convolution])[
  ```python
        #TODO: first sequence incredibly unlikely to appear, balance this
  ```
]

In this work, we improve on this by using a different training dataset loading strategy from DDC and DDCL, which we found to be more efficient. We segment all charts into constant length blocks of frames during training, and we do not consider frames occuring before the first step of a chart or after the last step of it. All the blocks of a chart have the same amount of frames, except possibly for the last, which can have fewer.
#footnote[In the implementation, the returned blocks always have a fixed block size (unroll length), but the values of the last block of a chart are padded with zeroes if it is shorter than the block size. To account for this, a binary mask is also associated with each block, indicating for each frame whether the result of that frame should be considered for learning or not. This mask is applied to the loss values of the model executed on the block before being summed for gradient descent.]
 Associated with each chart block are the audio feature contexts of the frames (the model inputs) and the target step placement values (the expected model outputs).
By using binary search, we can access any particular block of the dataset by integer index, which we use to load the dataset in shuffled order. This way, we can organize the training process in proper epochs, that cover all the steps of the dataset, in random order.



For both CNN and CNN-LSTM models, we train to minimize cross-entropy loss, using batch gradient descent with a batch size of 256, and gradient clipping with a maximum norm of 5. The CNN-LSTM model is trained with backpropagation through time on frame blocks of length 100 from the charts. Training was performed with the Adam optimizer
with a learning rate of $10^(-3)$ and weight decay of $10^(-4)$.

In order to execute the placement models for evaluation and inference, we use peak picking to determine the possible step placement times.
We first convolve the model output probabilies on the entire song with a a hamming window to make the peaks smoother, and then apply peak picking to get the predicted onsets.


== Step selection

The step selection can be seen an autoregressive sequence generation problem. For each step position outputted by the step placement model, the step selection model receives information on
it previously generated steps, and returns the next predicted step. An LSTM architecture is applied, in which the input for an iteration is the previously generated step.
#footnote[Although this RNN only explicitly receives the last generated step as input each iteration, it still has access to its recurrent state, which may contain information about other previously generated steps].

Since this is done after the step placement is executed, and the timestamps of the steps
to be selected are already known, the selection model also receives additional step information, such as the time before the previous and next step of the current step in seconds ($delta$-time), #footnote[Time-before-step is zero for the first step, and time-after-step is zero for the last step.] whether it is the first step or not, and one-hot encoded chart difficulty. 

The model output is one-hot encoded with ($4^5 = 1024$) units, but the step input vector uses a more compact vector representation with 20 features, consisting of 5 one-hot encodings, one for each of the five arrows, indicating whether it is unpressed, step, hold or release.

The network architecture consists of a linear projection of 128 units, into a 2 layer standard LSTM with hidden size and input size of 128 and 50% dropout, followed by a projection of the LSTM hidden state into the output $1024$ nodes, which is then used with softmax to determine the output step. The architecture is illustrated in @selection_diagram

  #figure(
    image("selection_diagram.png", width: 25%),
    caption: [Diagram of the LSTM step selection architecture]
  ) <selection_diagram>

=== Training Methodology

We use the same epoch-based training strategy as used in step placement. We train using mini-batch gradient descent with batch size of 64 and using sequences of 100 elements, minimizing cross-entropy loss. During training, the ground-truth step sequence is fed to the model. 
Training was performed with the Adam optimizer
with the same parameters as step placement, learning rate of $10^(-3)$ and weight decay of $10^(-4)$.

#pagebreak()
