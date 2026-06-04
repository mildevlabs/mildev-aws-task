overview tugas 

Dalam membuat modul terraform reusable ini saya tidak 100% murni buatan sendiri, 
karena saya juga masih belajar dan dibantu dengan AI, saya juga menganalisa dan membandingkan dengan kegiatan saya di on premise ada kesamaan, mungkin ke depan nya akan saya jalankan kode ini di aws langsung namun karena keterbatasan waktu saya belum bisa eksperimen di aws saya, jadi kurang lebih sebagai berikut :

disini saya membuat 4 component yaitu :
1. ALB (load balancer) jika di on premise saya gunakan nginx
2. Codebuild (sebagai yang build apps) jika di on premise saya gunakan github runner / gitlab runner
3. Codepipeline (sebagai otomatisasi deploy) jika di on premise saya gunakan gitlab ci cd / github actions
4. ECS / elastic container services (sebagi tempat apps berjalan) jika di on premise saya gunakan vm dan pasang docker utk jalankan image

saya kumpulkan 4 hal itu jadi modules, dan di setiap modules saya buatkan struktur yang standar seperti yang diminta yaitu ada main, outputs dan variable

1. main : ini adalah isi utama yang kita deklarasikan, disini kita membuat resource nya dari aws
2. variabel : ini adalah tempat kita utk definisikan variable biar kita gak ngulang2 penulisan yg di main
3. output : nah ini untuk keluarin informasi agar bisa di gunakan di module lain, kalau di programming ya kayak return

Module ECS (elastic Container Service)
1. disini ada 7 resource yang digunakan yaitu aws_ecs_cluster.this, aws_iam_role.ecs_execution_role, aws_iam_role_policy_attachment.ecs_execution, aws_iam_role.ecs_task_role, aws_ecs_task_definition.this, aws_security_group.ecs, aws_ecs_service.this

Module ALB (aplikasi load balancer)
1. disini ngebentuk 4 reousrce yaitu aws_security_group.alb, aws_lb.this, aws_lb_target_group.this, aws_lb_listener.http

Module Codebuild 
1. disini ngebentuk 3, aws_iam_role.codebuild sebagai IAM role, aws_iam_role_policy.codebuild_policy sebagai IAM Policy, dan aws_codebuild_project.this sebagai codebuild project.

Module codepipeline
1. disini ngebentuk 4 resouce yaitu aws_s3_bucket.artifact_store sebagai bucker s3 nya, aws_iam_role.codepipeline sebagai IAM role, aws_iam_role_policy.codepipeline_policy swbagai iam policy, dan aws_codepipeline.this


Secara umum platform deployment container ini sebagai berikut :

1. ketika developer push kode ke repository maka nanti code pipeline akan ambil resource (tentunya dengan credential yang udah kita deklrasi di tfvars) kemudian codepipeline akan mengirim sourcecode ke bagian 'codebuild', nah disini nanti akan ngebuild file dockerfile kita dan menjadikan image, setelah image jadi baru kemudian image itu akan disimpan ke registry, disini pake ECR (elastic container registry), kemudian nanti lanjut ke tahap deployment ke elastic container service berdasarkan json yang udah di buat di tahap build, dan ecs akan menjalankan container, nah setelah jadi barulah peran si ALB untuk mengarahkan traffic di main.tf modul alb udah kita set arus masuk dan keluar nya apa apa saja, disini dari user masuk ke alb baru ke target group baru ke ecs service dan masuk ke container yang kita pasang

2. deklarasikan secret kita di tfvars, seperti token ke github kita dan repo kita, ini biar bisa di akses sama platform si github kita

3. di variable roor folder itu adalah konfigurasi yang di pakai ke module module di bawah nya seperti aws region yang kira deklarasikan disini dan sebagainya


