# Gary

Gary is a simple tool for batch-cloning/pulling multiple student submissions via git.

He has no commandline switches at the moment, but expects a "gitlist.csv" in the same folder as himself.

The expected csv format is like this:

    Course,Assignment,Name,Urls
    Programming 101,Test 1,Bergström Mikael,https://github.com/krank/gary
    Programming 101,Test 1,Testsson Test,https://github.com/krank/example
    ...

Yes, the header is expected. Gary is quite particular about his CSVs. And don't feed him non-valid git urls.

First column is the course, second is the assignment, third is the student's name, fourth column is one or more git repo URLs. Multiple repos are expected to be surrounded by "" and separated by commas:

    Programming 101,Test 1,Bergström Mikael,"https://github.com/krank/gary,https://github.com/krank/example"

Gary will, when invoked, create subfolders in the current folder based on student names.

For students with only one git repo specified, he will then clone that repo into the student's folder.

For students with two repos specified, he will create numbered subfolders – git1, git2, git3 etc.

Folders that already exist are not duplicated or recreated, and if a local git repo is detected where Gary is supposed to clone one, he pulls instead.

This means Gary can be invoked first to make an initial structure and clone each student's work, then also be called upon to update the local repos.

If the csv file is changed, old folders stay in place but new ones are created (and new repos are cloned).