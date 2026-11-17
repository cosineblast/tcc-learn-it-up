
This chapter presents the results obtained with the implemented step selection and placement models, alongside some samples of generated charts.

In this project, we apply a 8/1/1 dataset split for training, evaluation and testing. All work and optimization is done with the training and evaluation datasets, the testing dataset is only used for the final evauation. In order to avoid leaking testing data information into the training set, charts over the same song are always kept in the same partition.

== Step Placement

#import "stuff.typ": critical, todo

The CNN-LSTM and CNN models are compared against a logistic regressor, also trained with gradient descent, on the same training configuration as the CNN or CNN-LSTM. The average F1 score, precision, recall and AUC score is presented for each model in #todo[TABLE1]. These scores are all computed considering the 20ms correctness window mentioned earlier, and are always computed using the best threshold for each chart.
The average best thresholds per difficulty are presented in #todo[TABLE2].
We did not find it meaningful to report accuracy, since the dataset is very sparse, with 90% of steps being empty.

#todo[Table with numbers]

#critical[Implement the logistic regressor onset model for comparison]

/* current commit: 5e683544

Randomly initialized network scores:
{
  "avg_precision": 0.25154369489526734,
  "avg_recall": 0.45120055719505237,
  "avg_fscore": 0.3110725868724855,
  "avg_loss": "0.6867527365684509",
  "avg_raw_auc_score": 0.04785824495860907,
  "avg_aligned_auc_score": 0.19526364277446626,
  "avg_accuracy": 0.8993858071583267,
  "avg_best_thresholds": {
    8: "0.4964026212692261",
    13: "0.4963773190975189",
    15: "0.4963770806789398",
    17: "0.49633872509002686",
    12: "0.49635037779808044",
    18: "0.4963630139827728",
    20: "0.49632692337036133",
    22: "0.4963923692703247",
    24: "0.4963490068912506",
    16: "0.49635058641433716",
    19: "0.4963841438293457",
    21: "0.49633994698524475",
    23: "0.496319055557251",
    2: "0.49642613530158997",
    4: "0.49635523557662964",
    7: "0.4963998794555664",
    10: "0.496319979429245",
    14: "0.4962908923625946",
    3: "0.4964866042137146",
    5: "0.49646544456481934",
    11: "0.4963492751121521",
    6: "0.49639037251472473"
  }
}

One epoch
evaluation=FullEvaluation(
  avg_precision=np.float64(0.6885435469015866)
, avg_recall=np.float64(0.785920123665683)
, avg_fscore=np.float64(0.7276860027052738)
, avg_loss=np.float32(0.13711438)
, avg_raw_auc_score=0.4508515905099057
, avg_aligned_auc_score=0.7496464605610039
, avg_accuracy=0.9725075950474138
, avg_best_thresholds={
, 2: np.float32(0.039572038)
, 3: np.float32(0.0781476)
, 4: np.float32(0.068061106)
, 5: np.float32(0.16346681)
, 6: np.float32(0.28543037)
, 7: np.float32(0.15487628)
, 8: np.float32(0.15360159)
, 10: np.float32(0.19291475)
, 11: np.float32(0.16210973)
, 12: np.float32(0.17970003)
, 13: np.float32(0.19938582)
, 15: np.float32(0.22617911)
, 16: np.float32(0.18999958)
, 17: np.float32(0.1750828)
, 18: np.float32(0.2681632)
, 19: np.float32(0.19314437)
, 20: np.float32(0.12099214)
, 21: np.float32(0.1936158)
, 22: np.float32(0.19555166)
, 24: np.float32(0.15139894)
, 23: np.float32(0.16951635)
*/


In general, the model ended up using low ideal thresholds for placement activation, around 0.18. #todo[compute average]. The lower levels (4 and less) ended up using even lower thresholds, next to 0.04.

// we got results as good as DDC!
#todo[measure performance accross difficulties]

== Step Selection

#todo[measure performance accross step types]


#pagebreak()
