select * from read_csv('data/financial/*.csv', header = true, all_varchar = true, union_by_name = true)
