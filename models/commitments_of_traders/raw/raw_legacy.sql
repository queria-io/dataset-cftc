select * from read_csv('data/legacy/*.csv', header = true, all_varchar = true, union_by_name = true)
