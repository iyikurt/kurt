# Background jobs

```sh
kurt generate job Notify     # app/jobs/notify_job.iyi, test/notify_job_test.iyi, and the queue's table
kurt db:migrate
```

```iyi
# app/jobs/notify_job.iyi
class NotifyJob < ApplicationJob
  queue_as :default
  retry_attempts 5

  def perform(post : Post, user : User)
    PostMailer.created(post, user).deliver_now!
  end
end
```

```iyi
NotifyJob.perform_later(@post, current_user.as(User))!   # the job's id | DBError
NotifyJob.perform_later(@post, user, wait: 300)!         # in five minutes
NotifyJob.perform_later(@post, user, on: tx)!            # only if the transaction commits
NotifyJob.perform_now(@post, user)                       # here, without the queue
```

- Jobs wait in the `kurt_jobs` table, on SQLite and PostgreSQL alike.
  `kurt generate job` writes its migration once.
- `perform`'s arguments are kept as JSON: `String`, `Int32`, `Int64`,
  `Float64`, `Bool`, `Time`, nil (for a `String?` argument), arrays of
  these, and models. A model is kept as its id and found again when the
  job runs. A record deleted in between fails the
  job.
- Each public `perform` gets `perform_later` and `perform_now` as class
  methods.

The worker runs inside the server, on a thread of its own, when the
application has a queue. `KURT_JOBS_IN_SERVER=0` turns that off; then
`kurt jobs` (or `./bin/blog jobs` on a server) runs it alone. Any number of
workers can share the queue: on PostgreSQL a worker takes a job with
`FOR UPDATE SKIP LOCKED`, and on SQLite the database takes one writer at a
time.

- A job fails when `perform` answers an error (hand it up with `!`). It
  runs again after attempts⁴ + 2 seconds (3, 18, 83, 258...), until its
  attempts are spent (5, or `retry_attempts 3`). Then it stays in the table
  with `failed_at` and `last_error`.
- A job that panics (`raise`) is caught in its own task. The panic is its
  error, and the worker goes on.
- A job a worker took and never finished (the process was killed) is taken
  again after 15 minutes.
- A finished job is deleted.
- Workers poll the table every second when it is empty.

Tests (`kurt test`) do not run a worker:

```iyi
clear_jobs.as(Nil)
res = dispatch(app, form_request("POST", "/posts", "post%5Btitle%5D=Hi")).response
assert enqueued_jobs.as(Array).size == 1      # the jobs waiting: job_class, arguments, attempts...
assert perform_enqueued_jobs == 1             # runs the jobs that are due, and those they enqueue
assert deliveries.last.subject == "Your post is up: Hi"
```

`failed_jobs` lists the ones whose attempts are spent, and `make_jobs_due`
makes waiting jobs due now.
