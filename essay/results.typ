
This chapter presents and discusses the results obtained with the implemented step selection and placement models, alongside some samples of generated charts.

In this project, we apply a 8/1/1 dataset split for training, validation and testing. All work and optimization is done with the training and validation datasets, the testing dataset is only used for the final evaluation. In order to avoid leaking testing data information into the training set, charts over the same song are always kept in the same partition.

#import "stuff.typ": critical, todo

== Step Placement

The primary metric for evaluating step placement in this work is the per-chart F1 score. It is computed by executing the model on each chart to obtain the step placement confidence scores of each frame, and  selecting the threshold that maximizes the F1 metric on that chart. This is averaged over all charts to compose the final score. Predicted onsets are considered correct if they are within a 2 frame (20ms) radius of the real onsets. 

The CNN-LSTM and CNN models are compared against a simple logistic regressor, also trained with gradient descent, on the same training configuration as the CNN and CNN-LSTM.  All models were selected by training 10 epochs in the training dataset, selecting the model that maximizes F1 score in the validation dataset. The presented results are the metrics of the selected models evaluated on the testing dataset. 

The per-chart F1 score, precision, recall and area under precision-recall curve (PR-AUC) are presented for each model in @placement_metrics. The average best thresholds per difficulty of the CNN-LSTM model are presented in @placement_thresholds, alongside F1 score and PR-AUC
#footnote[Not all difficulties are presented in @placement_thresholds, because some difficulties did not end up being sampled in the testing dataset.].
We did not find it meaningful to report accuracy, since the dataset is very sparse, with 90% of steps being empty (so a model that always predicts "no" would already have an accuracy of over 90%).

 The CNN-LSTM architecture achieved the best performance in all metrics, with a F1 score of $0.7514$ and PR-AUC of $0.7687$. The reported recall is superior to the precision in all models.
 The lowest difficulties achieved lower scores, with the lowest F1 score of 0.4127 coming from level 2 and the highest F1 score being level 10 at 0.8474.
#todo[Add average threshold]


#figure(
  table(
    columns: (1fr, 1fr, 1fr, 1fr, 1fr),
    align: center + horizon,
    inset: 10pt,
    table.header(
      [*Model*], [*Precision*], [*Recall*], [*F1*], [*PR-AUC*]
    ),

    [Logistic], [66.19%], [76.51%], [0.7018], [0.7129],
    [CNN], [69.21%], [79.45%], [0.7326], [0.7481],
    [CNN-LSTM], [70.69%], [81.37%], [0.7514], [0.7687],
  ),
  caption: [Step placement model performance results]
) <placement_metrics>


== Step Selection

For step selection, the primary metric used to evaluate and compare models is the per-chart accuracy mean. This is computed by executing the selection model with the ground truth steps of the chart as input sequence, and comparing the predicted step sequence with the ground truth steps on each chart.
#footnote[Shifted by 1 step, since the model has to predict the step outputs.]

We evaluate models of the LSTM architecture, trained with sequences of size 5 and 64 steps, and trained with and wihout difficulty information, totaling four models.
The accuracy and average loss is reported in @selection_results.
The best performing model on this task was the LSTM64 including difficulty data, with an accuracy of 56.71%. Difficulty information only increased performance marginally, whereas training with longer sequences provided significant improvement in accuracy.

#figure(
  table(
    columns: (1fr, 1fr, 1fr),
    align: center + horizon,
    inset: 10pt,
    table.header(
      [*Model*], [*Accuracy*], [*Loss*] 
    ),
    [LSTM5]              , [53.90%], [1.422],
    [LSTM5 + Difficulty] , [54.38%], [1.391],
    [LSTM64]             , [56.46%], [1.332],
    [LSTM64 + Difficulty], [56.71%], [1.324]
  ),
  caption: [Average per-chart accuracy accuracy for step selection models.]
) <selection_results>


Additionally, during evaluation, we classify the non-empty steps of the charts as one of Regular Step, Hold Step, End of Hold, and Mixed Step. Stepcodes containing only one type of step are assigned to its respective class, and stepcodes containing more than one kind of step are assigned to the Mixed Step class. We apply this classification to ground truth steps as well as the predicted model output steps for comparison.
@selection_confusion presents the classification percentages of each step type by the LSTM64 model, whereas @per_class_stats presents the precision, recall and F1 regarding each of the classes. Note that these class-related statistics only measure the capability of the model of producing steps in the right step class, unlike @selection_results which reports precise step prediction results.


#figure(
  table(
  columns: (1fr, 1fr, 1fr, 1fr, 1fr),
  align: center + horizon,
  inset: 10pt,
    [], table.vline(), [*Normal*], [*Hold*], [*End Hold*], [*Mixed*],
    [*Normal*],  [77.12%], [1.63%], [0.38%], [0.29%],
    [*Hold*],  [4.66%], [4.29%], [0.38%], [0.1%],
    [*End Hold*],  [0.14%], [0.03%], [7.9%], [0.21%],
    [*Mixed*],  [0.73%], [0.29%], [0.45%], [1.39%],

  ),
  caption: [Scaled step type confusion matrix correlation for best performing selection model. The entry at row $i$ and column $j$ indicates the percentage of steps belonging to class $i$ but classified as $j$. ]
) <selection_confusion>

#figure(
  table(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: center + horizon,
  inset: 10pt,
    table.header(
      [*Class*], [*Precision*], [*Recall*], [*F-score*]
    ),

    [*Normal*], [93.31%], [97.1%], [95.16%],
    [*Hold*], [68.75%], [45.55%], [54.8%],
    [*End Hold*], [86.75%], [95.46%], [90.9%],
    [*Mixed*], [70.09%], [48.62%], [57.41%],
  ),
  caption: [Class assignment precision, recall and F-score for each of the step classes of best performing selection model.]
) <per_class_stats>



== Discussion

WIP.

#let note = footnote[DDC presents two kinds of F scores. The score equivalent to the one used in this work is presented in DDC as $"F-score"^c$.]

We achieved very similar results to the ones presented in the reference paper DanceDanceConvolution, which we set as the baseline for the metric comparison. DDC uses two datasets, one with a single author, and one with multiple authors (like ours). For both step placement and selection, they got better scores in the single-author dataset. When comparing our result metrics with theirs in the multi-author dataset, we achieved better performance in both step placement and step selection. Their best metrics in the multi-author dataset were 0.697 F-score #note and 0.680 AUC,
whereas we achieved 0.751 and 0.769 for these respectively. For step selection, we achieved 56.71% accuracy in this category, compared to 45.4% in theirs.
However, for step placement, their best performance for the single-author dataset was 61.3%, superior to ours.


placement:

- we tried doing beat based onset but we could not get any better performance as reported in DDCL.
- we believe this is because of the inconsistent BPM information in charts.
- we now know how to solve this (rebuilding the charts using scroll attribute).
- unlike in DDC, we did not divide difficulty levels by easy medium hard but instead by fine-grained pump it up level. further work should be done to verify whether fine grained levels is statistically significant. an interesting outcome is that while in ddc higher level charts have the better score, in our work, the best onset scoring was in medium difficulty levels (peak is level 10).
- another alternative to test, is whether NPS would do a better job than difficulty

- it would be nice to compare our work with DDCL but the numbers reported for their implementation of the DDC models do not match the numbers reported in the original paper, so it is difficult to say wether it makes a difference or not

selection:
- selection has deplorable accuracy, but it is over 1024 clases so its not that bad
- step 

- #todo[Add my opinions on charts]

- I think frame-based generation is a crime but since pump does not color notes, frame based step generation is not as much as an offense as it is to DDC.
- Step selection not using background music is also a crime.
- Like in DDC, adding difficulty did not improve performance considerably but
we did not get worse performance due to overfitting, like described in the original paper. I think that is because of the fact pump difficulty encodes some information about charting styles.

- holds are not very classified correctly.

Additionally, Pump it Up has a database #link("https://www.piucenter.com/")[piucenter.com] that classifies, for every Pump it Up chart, the different
kinds of styles that are present in the chart. This information can help training models that are more well directed in particular charting styles,
as mentioned as a potential improvement in the paper DDCL:

#quote(attribution: [DanceDanceConvLSTM])[
  The Fraxtil dataset
  contains a mixture of technical and stream based
  charts, which likely creates some confusion in
  the training process. Future models may benefit
  from selecting a charting discipline and training
  a model particular to that task.
]

// We found no little to no correlation between difficulty levels and selection peformance, with the largest correlation being -0.13 for the best performing model, and not surpassing 0.1 in absolute value for the others.


#figure(
  table(
    columns: (auto, auto, auto, auto),
    align: center + horizon,
    inset: 10pt,
    table.header(
      [*Difficulty*], [*Threshold*], [*F1*], [*PR-AUC*]
    ),
    [ 2], [0.20214], [0.4127], [0.3076],
    [ 3], [0.11454], [0.5266], [0.3582],
    [ 4], [0.22181], [0.6020], [0.5419],
    [ 5], [0.16250], [0.6650], [0.6152],
    [ 6], [0.16303], [0.5552], [0.4583],
    [ 7], [0.28721], [0.7493], [0.7811],
    [ 8], [0.27494], [0.6461], [0.5802],
    [ 9], [0.19130], [0.7829], [0.7910],
    [10], [0.17046], [0.8474], [0.9043],
    [11], [0.23677], [0.8369], [0.8541],
    [12], [0.16037], [0.8090], [0.8301],
    [13], [0.24808], [0.8068], [0.7813],
    [14], [0.22057], [0.7921], [0.8383],
    [15], [0.25868], [0.7258], [0.7272],
    [16], [0.27891], [0.7786], [0.8165],
    [17], [0.22324], [0.7611], [0.8140],
    [18], [0.32898], [0.7951], [0.8472],
    [19], [0.21271], [0.7621], [0.8091],
    [20], [0.22662], [0.7752], [0.8408],
    [21], [0.25424], [0.7982], [0.8536],
    [22], [0.25612], [0.8143], [0.8683],
    [23], [0.25584], [0.7936], [0.8413],

  ),
  caption: [Average best thresholds and scores for each difficulty of the CNN-LSTM placement model.]
) <placement_thresholds>


#pagebreak()


