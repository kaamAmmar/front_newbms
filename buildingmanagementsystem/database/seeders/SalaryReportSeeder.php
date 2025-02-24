<?php

namespace Database\Seeders;

use App\Models\Employee_salary_setup;
use Illuminate\Database\Seeder;

class SalaryReportSeeder extends Seeder
{
    /**
     * Run the database seeds.
     *
     * @return void
     */
    public function run()
    {
        $salaryReport=[
            [
                "user_id"=>"4",
                "building_id"=>"1",
                "emp_name"=>"Employee1",
                "emp_designation"=>"workerX",
                "periode_code"=>"2023M1",
                "emp_amount"=>"200",
                "emp_issue_date"=>"2023-01-15"
            ],
            [
                "user_id"=>"4",
                "building_id"=>"1",
                "emp_name"=>"Employee2",
                "emp_designation"=>"workerY",
                "periode_code"=>"2023M1",
                "emp_amount"=>"260",
                "emp_issue_date"=>"2023-01-15"
            ],
            [
                "user_id"=>"4",
                "building_id"=>"1",
                "emp_name"=>"Employee3",
                "emp_designation"=>"workerZ",
                "periode_code"=>"2023M1",
                "emp_amount"=>"270",
                "emp_issue_date"=>"2023-01-15"
            ],
        ];
        foreach ($salaryReport as $key => $value) {
            Employee_salary_setup::create($value);
        }
    }
}
