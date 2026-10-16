# From the repository root, run source('R/run_all.R')
if (!dir.exists('figures')) dir.create('figures')
for (f in sprintf('R/%02d_%s.R',1:5,c('circular_statistics','jfk_wind','von_mises','axial_statistics','cosine_similarity'))) {
  cat('\nRunning',f,'\n'); source(f,local=new.env(parent=globalenv()))
}
cat('\nFinished. See figures/ for five PNG files.\n')
