select * from read_csv('data/index_trader/*.csv', header = true, all_varchar = true, union_by_name = true)
