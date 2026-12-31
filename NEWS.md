# BEACON 0.0.0.9001

* Corrected the survival event of GSE48075, GSE48276 and GSE70691, which is the wrong way round in the files of Zenodo record 15650271. `OS` and `DSS` are swapped when these studies are loaded, with a message. Files are recognized by their MD5, so a corrected Zenodo version is left alone. See `corrections/survival_events_2026-12-31`.
* `beacon_load()` works with `what = "expr"` and `what = "meta"`. It called a function that did not exist.
* `beacon_load(what = "se")` matches expression and clinical data by sample name. It used to fail for the seven studies whose clinical file covers only part of the expression samples: GSE13507, GSE2109, GSE31189, GSE32548, GSE38264, GSE69795 and GSE70691.
* `beacon_download()` checks a saved file before using it and downloads it again if Zenodo has a different version.
