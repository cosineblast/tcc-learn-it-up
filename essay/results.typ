
This chapter presents and discusses the results obtained with the implemented step selection and placement models, alongside some samples of generated charts.

In this project, we apply a 8/1/1 dataset split for training, validation and testing. All work and optimization is done with the training and validation datasets, the testing dataset is only used for the final evaluation. In order to avoid leaking testing data information into the training set, charts over the same song are always kept in the same partition.

#import "stuff.typ": critical, todo

== Step Placement

The primary metric for evaluating step placement in this work is the per-chart F1 score. It is computed by executing the model on each chart to obtain the step placement confidence scores of each frame, and  selecting the threshold that maximizes the F1 metric on that chart. This is averaged over all charts to compose the final score. Predicted onsets are considered correct if they are within a 2 frame (20ms) radius of the real onsets. 

The CNN-LSTM and CNN models are compared against a simple logistic regressor, also trained with gradient descent, on the same training configuration as the CNN and CNN-LSTM.  All models were selected by training 10 epochs in the training dataset, selecting the model that maximizes F1 score in the validation dataset. The presented results are the metrics of the selected models evaluated on the testing dataset. 

The per-chart F1 score, precision, recall and area under precision-recall curve (PR-AUC) are presented for each model in @placement_metrics. The average best thresholds per difficulty of the CNN-LSTM model are presented in @placement_thresholds, alongside F1 score and PR-AUC. 
#footnote[Not all difficulties are presented in @placement_thresholds, because some difficulties did not end up being sampled in the testing dataset.]
We did not find it meaningful to report accuracy, since the dataset is very sparse, with 90% of steps being empty.

 The CNN-LSTM architecture achieved the best performance in all metrics, with a F1 score of $0.7514$ and PR-AUC of $0.7687$. The reported recall is superior to the precision in all models.
 The lowest difficulties achieved lower scores, with the lowest F1 score of 0.4127 coming from level 2 and the highest F1 score being level 10 at 0.8474.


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
  caption: [Average best thresholds and scores for each difficulty of the CNN-LSTM model.]
) <placement_thresholds>


== Step Selection

For step selection, the primary metric used to evaluate and compare models is the per-chart accuracy mean. This is computed by executing the selection model with the ground truth steps of the chart as input sequence, and comparing the predicted step sequence with the ground truth steps on each chart.
#footnote[Shifted by 1 step, since the model has to predict the step outputs.]

We evaluate two models of the LSTM architecture, trained with sequences of size 5, 32 and 64 steps respectively, with the accuracy and average loss being reported in @selection_results.
The best performing model on this task was the LSTM64 with an accuracy of 56.46%, but the other models do not fall far behind, with accuracies of 53.9% for LSTM5 and an identical 56.45% for LSTM32.

Additionally, during evaluation, we classify the non-empty steps of the charts as being one of Regular Step, Hold Step, End of Hold, and Mixed Step. Stepcodes containing only one type of step are assigned to its respective class, and stepcodes containing more than one kind of step are assigned to the Mixed Step class. We apply this classification to ground truth steps as well as the predicted model output steps for comparison.
@selection_confusion presents the classification percentages of each step type by the LSTM64 model, whereas @per_class_stats presents the precision, recall and F1 regarding each of the classes. Note that these class-related statistics only measure the capability of the model of producing steps in the right step class, unlike @selection_results which reports precise step prediction results.

#figure(
  table(
    columns: (1fr, 1fr, 1fr),
    align: center + horizon,
    inset: 10pt,
    table.header(
      [*Model*], [*Accuracy*], [*Loss*] 
    ),
    [LSTM5], [53.90%], [1.422],
    [LSTM32], [56.45%], [1.320],
    [LSTM64], [56.46%], [1.332]
  ),
  caption: [Average per-chart accuracy accuracy for LSTM model with unroll of 5, 32 and 64]
) <selection_results>

#figure(
  table(
  columns: (1fr, 1fr, 1fr, 1fr, 1fr),
  align: center + horizon,
  inset: 10pt,
    [], [*Normal*], [*Hold*], [*End Hold*], [*Mixed*],
    [*Normal*],  [76.96%], [1.82%], [0.37%], [0.28%],
    [*Hold*],  [4.66%], [4.31%], [0.38%], [0.07%],
    [*End Hold*],  [0.16%], [0.04%], [7.92%], [0.17%],
    [*Mixed*],  [0.78%], [0.29%], [0.47%], [1.32%],
  ),
  caption: [Scaled step type confusion matrix correlation for LSTM with unroll of 64. The entry at row $i$ and column $j$ indicates the percentage of steps belonging to class $i$ but classified as $j$. ]
) <selection_confusion>

#figure(
  table(
  columns: (1fr, 1fr, 1fr, 1fr),
  align: center + horizon,
  inset: 10pt,
    table.header(
      [*Class*], [*Precision*], [*Recall*], [*F1*]
    ),

    [*Normal*], [0.93224763], [0.96890142], [0.95022119],
    [*Hold*], [ 0.66739103], [ 0.45771623], [ 0.54301615],
    [*End Hold*], [0.86637364], [0.95654594], [0.90922957],
    [*Mixed*], [0.71905278], [0.46223538], [0.56272744],
  ),
  caption: [Scaled step type confusion matrix for LSTM with unroll of 64.]
) <per_class_stats>


== Discussion

WIP.

placement:
- the placement model thresholds were low, average around abcd
- this work achieves results similar to, or even better than the ones presented original reference paper DanceDanceConvolution.
 #footnote[DDC presents two kinds of F1 scores. The score equivalent to the one used in this work is presented in DDC as $"F-score"^c$.]
- we got ABCD in our best model, they got XYZ in their best model, which are comparable.
- lowest difficulties have low F1 score, but they start improving on medium levels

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
- LSTM32 = LSTM64 so sequence length does not matter that much = not learning / using long range relationships very well

- I think frame-based generation is a crime but since pump does not color notes, frame based step generation is not as much as an offense as it is to DDC.
- Step selection not using difficulty nor background music is also a crime.
#pagebreak()



