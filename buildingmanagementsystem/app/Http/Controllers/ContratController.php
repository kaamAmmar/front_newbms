<?php

namespace App\Http\Controllers;

use PDF;
use Carbon\Carbon;
use App\Models\Rent;
use App\Models\period;
use App\Models\contrat;
use App\Models\Periode;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Request as Input;


class ContratController extends Controller
{
    public function addContract(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required',
            'contract_periodicity' => 'required',
            'contract_advance' => 'required',
            'contract_rent_per_period' => 'required',
            'contract_date' =>'required' 
        ]);
        if ($validator->fails()) {
            return response()->json([
                'status' => 422,
                'errors' => "All Fields Are required !",
            ]);
        } 
        else {
            $exist = contrat::where('unit_id', '=', Input::get('unit_id'))
                ->exists();
            if ($exist) {
                return response()->json([
                    'status' => 400,
                    'message' => "This Unit already taken !",
                ]);
            }
        else {
            $contrat = new contrat();
            $contrat->user_id = $request->input('user_id');
            $contrat->unit_id = $request->input('unit_id');
            $contrat->contract_periodicity = $request->input('contract_periodicity');
            $contrat->contract_advance = $request->input('contract_advance');
            $contrat->contract_rent_per_period = $request->input('contract_rent_per_period');
            $contrat->contract_date = date('Y-m-d', strtotime($request->input('contract_date')));
            $contrat->contract_status = $request->input('contract_status');
            $contrat->tenant_id = $request->input('tenant_id');
            $contrat->contract_fixed_charge = $request->input('contract_fixed_charge');
            $contrat->contrat_modalite_rupture = $request->input('contrat_modalite_rupture');
            $contrat->contract_share = $request->input('contract_share');
            $contrat->contract_end_time = $request->input('contract_end_time');
            $contrat->contract_reminder_date = $request->input('contract_reminder_date');
            if($contrat->save()){
            return response()->json([
                'status' => 200,
                'message' => "Contract Added Successfully"
            ]);
            }
            
    }
}}
    public function getContratById(){
        $contrat= contrat::orderBy('contract_id', 'desc')
        ->skip(0)->take(1)
        ->get();
        return $contrat;
    }

   

    public function getContrat(){
        $contrat= contrat::all();
        return $contrat;
    }




    public function getContratReport(Request $request){
        /*$status=$request->query('status');
        $unit_id=$request->query('id');
        $code=$request->query('code');
        $contrats=contrat::where('contract_status',$status)
        ->orWhere('periode_code', $code)
        ->orWhere('unit_id',$unit_id)
        ->get();*/
     /*   code = 2023M1 => jan  => 1 
         
         tab[1]=> ['M']
         tab[4]=>['M,b,q']*/

        $status=$request->query('status');
        $unit_id=$request->query('id');
        $code=$request->query('code');
        $contrats=contrat::where('contract_status',$status)
        ->orWhere('periode_code',$code)
        ->orWhere('unit_id',$unit_id)
        ->get();
        foreach($contrats as $contrat){

           $contrat->period=Periode::select('periode_libelle')->where('periode_code',$contrat->periode_code)->first();
        }
        return response()->json([
        "data"=> $contrats,
        "status" =>200
        ]);
    }
    
     public function getContratsReceipts(Request $request){


        $code=$request->query('code');
        $contrats;
        if($code!=""){
            $date=Periode::
            select('periode_enddate','periode_startdate')
            ->where('periode_code',  $code)
            ->first();
            $monthNumber = Carbon::createFromFormat('Y-m-d',$date->periode_enddate)->format('m');
            $Keys=[
                "01"=>['Mensuel'], 
                "02"=>['Mensuel','Bimestriel'], 
                "03"=>['Mensuel','Trimestriel'], 
                "04"=>['Mensuel','Bimestriel','Quadrimestriel'], 
                "05"=>['Mensuel'], 
                "06"=>['Mensuel','Semestriel','Trimestriel','Bimestriel'], 
                "07"=>['Mensuel'], 
                "08"=>['Mensuel','Bimestriel','Quadrimestriel'], 
                "09"=>['Mensuel','Trimestriel'], 
                "10"=>['Mensuel','Bimestriel'], 
                "11"=>['Mensuel'], 
                "12"=>['Mensuel','Semestriel','Trimestriel','Quadrimestriel','Bimestriel','Annuel'], 
            ];
            $arryKeys= $Keys[$monthNumber];
            $contrats=contrat::select('*')
            ->whereIn('contrat_periodicity',$arryKeys)
            ->whereDate('contrat_start_date','<=',$date->periode_startdate)
            ->whereDate('contrat_end_date','>=',$date->periode_startdate)
            ->get();
           
            foreach($contrats as $contrat){
                $contrat->period=Periode::select
                ('periode_code','periode_startdate','periode_enddate')->where('periode_periodicity',$contrat->contrat_periodicity)
                ->where('periode_enddate',$date->periode_enddate)->first();
               
            }

            foreach($contrats as $contrat){
                if(Rent::where('contrat_code',$contrat->contrat_code)
                ->where('period_code',$contrat->period->periode_code)->exists()){
                    $contrat->exist=1;
                }   else{
                    $contrat->exist=0;
                }
            }

        }
        
    
        return response()->json([
            "data"=>$contrats, 
            "status" =>200
        ]);
     }
     public function getConById($id){
        $contrat= contrat::where('contrat_id', $id)->first();
        return $contrat;
    }

    public function samplePDF($id)
    {
        $contrat= contrat::where('contract_id', $id)->first();
        $unit = $contrat ["unites"];
        // var_dump( str_replace('00:00:00', '', $contrat["contract_end_time"]));
        // var_dump( $contrat["contract_date"]);

        // exit;
        $lg = Array();
        $lg['a_meta_charset'] = 'UTF-8';
        $lg['a_meta_dir'] = 'rtl';
        $lg['a_meta_language'] = 'fa';
        $lg['w_page'] = 'page';

// set some language-dependent strings (optional)
        PDF::setLanguageArray($lg);
        PDF::SetFont('dejavusans', '', 11);
        // PDF::Cell(0, 12, 'شركة ليبيا للتامين',0,1,'C');

        $html_content = '<h4 style="text-align: center;">شركة ليبيا للتامين <br/> الإدارة العامة <br/>عقد إيجار <br/>رقم ('.$contrat["id"].') لسنة (2022)</h4>
        		<br/><br/>
                <div>
                إنه في تاريخ '. date("Y/m/d") .'   م الموافق
                
                /1443 هـ بمدينة طرابلس تم الاتفاق بين كل من
 : <br/> <br/>             
                1- شركة ليبيا للتأمين شركة مساهمة ليبية مقرها الرئيسي مدينة طرابلس شارع صنعاء المتفرع من شارع الاستقلال عمارة الأمان، ص.ب: 2438 -80054، بريد مصور 218-4444178 البريد الإلكتروني 
               </div>
               <div>  <span> info_mus@libtamin.ly - </span>
               طرابلس ليبيا، ويمثلها في التوقيع على هذا العقد السيد/ عز الدين علي بن حمیده، بصفته مدير إدارة الاستثمار والمخول بالتوقيع على هذا العقد من قبل مدير عام الشركة. ويشار إليها

فيما بعد بـ
<b> (الطرف الأول)</b>

                </div>
                <div>
                2 - شركة <span>'.$contrat["users"]["buildings"]["building_name"].'</span> والكائن مقره الرئيسي بمدينة مصراته هاتف <span>'.$contrat["users"]["buildings"]["building_company_phone"].'</span> . ويمثله في التوقيع على هذا العقد السيد/ <span>'.$contrat["tenant_name"].'</span> بصفته Tenant . بريد الكتروني <span>'.$contrat["users"]["email"].'</span>  نقال

ويشار إليه في العقد بـ
<b> (الطرف الثاني) </b>.

                </div><br/>
                <h4 style="text-align: center;">تمهید</h4>
                <div>
                تأسيسا على شرعية حيازة وانتفاع الطرف الأول ورغبته في إيجار العقار المملوك له والكائن بعمارة ذات الرمال مصراته، وهو عبارة عن شقة بالدور <span>'.$unit["floors"]["floor_name"].'</span>  البرج <span>'.$unit["types"]["unit_type"].'</span>  تحت رقم <span>'.$unit["floors"]["floor_num"].'</span>  بمساحة إجمالية <span>'.$unit["floors"]["floor_area"].'</span> م تتكون من عدد <span>'.$unit["unit_roomnumber"].'</span>  حجرات وعدد حمامين ومطبخ وحيث إن الطرف الثاني يرغب في إيجار العقار الموصوف كمقر إداري لممارسة أنشطته وفقاً للتشريعات النافدة، فقد اجتمع الطرفان في مجلس هذا العقد وهما بأتم الأوصاف المطلوبة شرعاً وقانوناً
لغرض توثيق عقد إيجار فيما بينهما تمثلت أحكامه على النحو التالي:
                </div><br/>
                <h4 style="text-align: center;">مادة (1)</h4>
                <div>
                يعتبر التمهيد السابق جزء لا يتجزا من هذا العقد وياخذ أحكامه ويقرأ معه
                </div>
                <br/>
                <h4 style="text-align: center;">مادة (2)<br/>ملكية العقار
                </h4>
                <div>
                يقر الطرف الأول بأنه يملك العقار موضوع هذا العقد والسابق وصفه في التمهيد ملكية هادئة ومستقرة ولا ينازعه فيه أحد وأنه تحت حوزته وتصرفه ولم يسبق له التصرف فيه للغير، وغير معمل باية أثقال أو أحباء قانونية.
                </div>
                <br/>
                <h4 style="text-align: center;">مادة (3)<br/>تسليم العقار
                </h4>
                <div>
                يلتزم الطرف الأول وبمجرد التوقيع على هذا العقد أن يسلم الطرف الثاني العين المنتفع بها في حالة تصلح معها لأن تفي بما أهدت له من المنفعة وخالية من الشواغل والاشخاص، وفقا لما تم الاتفاق عليه في هذا المقد.
                 </div>
                 <br/>
                 <h4 style="text-align: center;">مادة (4)<br/> قيمة الانتفاع
                 </h4>
                 <div>
                 يلتزم الطرف الثاني بأن يدفع شهرياً إلى الطرف الأول مبلغا وقدره (<span>'.$contrat["contract_rent_per_period"].'</span>) دل فقط لا غير مقابل الانتفاع بالعين المؤجرة على أن تدفع قيمة (<span>'.$contrat["contract_advance"].'</span>)  دل مقدماً .
                  </div>
                ';

      

        PDF::SetTitle('contract PDF');
        PDF::AddPage();
        $html_content .='  <br/>
        <h4 style="text-align: center;">مادة (5)<br/> مدة الانتفاع
        </h4>
        <div>
        اتفق الطرفان على أن تكون مدة الانتفاع بالعين محل العقد خمسة سنوات اعتبارا من <span>'.date_format($contrat["contract_date"],"Y/m/d").'</span>م إلى <span>'.str_replace('00:00:00', '', $contrat["contract_end_time"]).'</span> م ، وتجدد لمدة مماثلة وذلك باتفاق الطرفين
        </div>
        <br/>
        <h4 style="text-align: center;">مادة (6)<br/> التزامات الطرف الثاني
        </h4>
        <ol>
        <li>
         يلتزم الطرف الثاني بأن يستعمل العين محل العقد في الغرض الموضح في التمهيد ولا يجوز له استعمالها لأي غرض آخر إلا بعد الحصول على الموافقة الكتابية من الطرف الأول. 
        </li>
        <li>
        عدم تأجير العين محل العقد من الباطن أو التنازل عنها للغير إلا بعد الموافقة الكتابية من الطرف الأول. 
        </li>
        <li>
         يلتزم الطرف الثاني بإجراء الترميمات الضرورية لحفظ العين محل العقد وملحقاتها من الهلاك والتلف الناشئ عن الاستعمال اليومي وتسليمها في حالة جيدة عند انتهاء العقد بمثل الحالة التي سلمت بها عند

        بداية سريان العقد.
        </li>
        <li>
         يلتزم الطرف الثاني بالسماح للأشخاص المحولين من قبل الطرف الأول بدخول العين محل العقد خلال ساعات العمل الرسمي أو في أي وقت مناسب آخر يحدده الطرف الثاني للاطلاع على حالتها أو حصر ملحقاتها والتأكد من حسن استعماله لها شريطة عدم إعاقة سير الأعمال الخاصة بالطرف الثاني وإثبات

        صفة المخول كتابة.
        </li>
        <li>
        إخطار الطرف الأول كتابيا بكل ما يلحق العقار من أضرار مهما كان مصدرها وكذلك الإخطارات

        المتعلقة بالعقار حال استلامه.

        </li>
        <li>
        يلتزم الطرف الثاني بعدم إحداث تعديلات أو إضافات بمحل العقد مثل شبكات الكهرباء او اندار الحريق او شبكات الاتصالات وغيرها من التعديلات إلا بعد احد الموافقة الكتابية من الطرف الاول وفي حالة إخلاله بهذا الالتزام يجوز للمالك إلزامه بإعادة العين محل العقد إلى الحالة التي كانت عليها إثناء استلامه

        لها مع إلزامه بالتعويض  
        </li>
        </ol>
        <br/>
        <h4 style="text-align: center;">مادة (7)<br/> التسليم والاستلام
        </h4>
        <div>
        يقر الطرف الثاني بأنه استلم العين محل العقد وملحقاته في حالة جيدة وخالية من الشوا والأشخاص

        وصالحة للاستعمال وفقا للغرض المراد الانتفاع لها من قبله
                </div>
                <br/>
                <h4 style="text-align: center;">مادة (8)<br/> فسخ العقد
                </h4>
                <div>
        
                يحق للطرف الأول فسخ العقد ومطالبة الطرف الثاني بإخلاء العين المؤجرة ولو قبل انتهاء مدة الايجار في حال

                تحقق إحدى الحالات الآتية:
                
                </div>
                <ol>
                <li>عدم قيام الطرف الثاني بوفاء الأجرة المستحقة عليه بموجب عقد الإيجار نظير انتفاعه بالعين المؤجرة

                خلال شهر من تاريخ التنبيه عليه بذلك بكتاب رسمي.</li>
                <li>إذا قام الطرف الثاني بتأجير العين المؤجرة من الباطن أو التنازل عنها للغير بدون إذن كتابي صريح من

                الطرف الأول.
                </li>
                <li>إذا استعمل الطرف الثاني العين المؤجرة أو سمح باستعمالها بطريقة تنافي شروط الإيجار المعقولة أو

                تضر بمصلحة الطرف الأول.
                </li>
                <li>إذا ثبت أن العين المؤجرة قد أصبحت آيلة للسقوط أو يخشى منها على سلامة المؤجرين ، أو في حالة عزم الطرف الأول هدم العين المؤجرة لإعادة بنائها مجددا، على أن يمنح الطرف الأول مهلة كافية للطرف الثاني لسحب كافة المنقولات والمحتويات التي سبق وضعها بالعقار، وأن يلتزم الطرف الأول

                بترجيع ما تم دفعه من أجرة مقدمة غير مستحقة وأن يعيد له قيمة الضمان دون نقص.</li>

                </ol><br/><br/><br/><br/>';
        PDF::Ln(3);
        $html_content .='
        <div>
        
        كما يحق للطرف الثاني فسخ العقد قبل انتهاء مدته في الحالات التالية: 
        
       
        <ol>

        <li>إذا أخل الطرف الأول بأحد الالتزامات المترتبة عليه بموجب هذا العقد أو المفروضة بموجب القانون.</li>
        <li>إذا قرر الطرف الثاني إنهاء العقد لأي سبب يرجع إلى تقديره الخاص وذلك شريطة إخطار الطرف الأول

        بثلاثة أشهر على الأقل.
        </li>

        </ol>
        </div>
        <br/>
        <h4 style="text-align: center;">مادة (9)<br/> سحب المنقولات
        </h4>
        <div>
        يحق للطرف الثاني عند انتهاء مدة العقد أو إنهائه لأي سبب كان سحب كافة المنقولات والمحتويات على حسابه الخاص التي سبق وضعها بالعقار وتسليم المبني للطرف الأول في نفس الوضعية التي كان عليها وقت التعاقد فيما عدا التلف أو التغير الناتج من الاستعمال اليومي والعادي والاستهلاكات المتعارف عليها.
        </div>
        
        <br/>
        <h4 style="text-align: center;">مادة (10)<br/> المصاريف الناشئة عن استعمال العين محل العقد 
        </h4>
        <div>
        يلتزم الطرف الثاني بسداد جميع المصاريف الناشئة عن استعماله العين محل العقد بما في ذلك مصاريف المياه والكهرباء والهاتف ، وكل الالتزامات الأخرى المباشرة التي تنشأ عن استعماله للعين محل العقد وذلك من تاريخ

        دخول هذا العقد حيز النقاد وحتى تاريخ انتهاء مدته.
        </div>
                
        <br/>
        <h4 style="text-align: center;">مادة (11)<br/> الضرائب والرسوم 
        </h4>
        <div>
        وتحمل الطرف الأول جميع الرسوم الضريبة التي يقتضيها هذا العقد.

        </div>

        <br/>
        <h4 style="text-align: center;">مادة (12)<br/> القوة القاهرة
        </h4>
        <div>
        لا يكون أي من الطرفين مسؤولا عن الإخفاق أو التأخير في القيام بأداء أي من التز ه بموجب هذا العقد إذا كان سبب الإخفاق أو التأخير خارجا عن إرادته وعن نطاق سيطرته (حادثة القوة القاهرة) وعلى الطرف المطالب بحادثة القوة القاهرة إخطار الطرف الآخر كتابيا عن أسباب التأخير أو التوقف ومدته وعليه اتخاذ كافة الخطوات

        المعقولة للتغلب على التأخير أو التوقف، وإذا كان الطرف المطالب بحادثة القوة القاهرة قد قام بالتزاماته بموجب
        
        هذا العقد فعندئذ يعلق الاتفاق لمدة استمرار القوة القاهرة.
        
        
        </div>
        
        <br/>
        <h4 style="text-align: center;">مادة (13)<br/> القانون الواجب التطبيق

        </h4>
        <div>
        يخضع هذا العقد في مالم يرد بشأنه نص لأحكام التشريعات النافدة ذات العلاقة والمعمول بها في ليبيا، كما يكون

        الاختصاص في فض ما قد ينشأ عنه من منازعات بين الطرفين للقضاء الليبي.
        </div>
        <br/>
        <h4 style="text-align: center;">مادة (14)<br/> عنوان المراسلة
        </h4>
        <div>
        تفق الطرفان بأن جميع الإعلانات والإخطارات التي يتحتم تبادلها بينهما لغرض تنفيذ هذا العقد ترسل عن طريق البريد العادي أو البريد الإلكتروني إلى الطرف الآخر حسب العنوان الموضح في مقدمة العقد وتكون جميع هذه المراسلات وبأي طريقة كانت سارية المفعول ومنتجة لأثارها من لحظة إرسالها.

        </div>';
        $html_content .='  <br/>
        <h4 style="text-align: center;">مادة (15)<br/>  للغة العقد
        </h4>
        <div>
        حرر هذا العقد باللغة العربية من أربع نسخ استلم كل طرف نسخة منه وسلمت الأخرى لجهات الاختصاص لإتمام

        إجراءات التنفيذ.
         </div>
         <br/>
        <h4 style="text-align: center;">مادة (16)
        </h4>
        <div>
        وقع الطرفان أدناه على هذا العقد بما يفيد اعتماده والعمل بما ورد فيه.

         </div> <br/><br/><br/><br/>
         <table width="100%" border="0" >
								<tr><td style="text-align: center;" width="50%">
                                الطرف الاول
                                <br/><br/><br/>
                                السيد / م عزالدين علي بن حميدة 
                                <br/><br/>
                                مدير إدارة الاستثمار 
                                <br/><br/>
                                شركة ليبيا للتأمين
                                </td>
								<td style="text-align: center;">
                                الطرف الثاني
                                <br/><br/><br/>
                                 السيد /
                                 <span>'.$contrat["tenant_name"].'</span>                                </td></tr>
							</table>';
        PDF::writeHTML($html_content, true, false, true, false, '');

       PDF::Output('SamplePDF.pdf', 'I');

        return response()->json([
            // 'print' => PDF::Output('SamplePDF.pdf'),
            'message' => 'Contract printed',
            'status' => 200,
        ]);
    }


 
    public function downloadPDF($id)
    {    
        $contrat= contrat::where('contract_id', $id)->first();
        $unit = $contrat ["unites"];
        // var_dump( str_replace('00:00:00', '', $contrat["contract_end_time"]));
        // var_dump( $contrat["contract_date"]);

        // exit;
        $lg = Array();
        $lg['a_meta_charset'] = 'UTF-8';
        $lg['a_meta_dir'] = 'rtl';
        $lg['a_meta_language'] = 'fa';
        $lg['w_page'] = 'page';

// set some language-dependent strings (optional)
        PDF::setLanguageArray($lg);
        PDF::SetFont('dejavusans', '', 11);
        // PDF::Cell(0, 12, 'شركة ليبيا للتامين',0,1,'C');

        $html_content = '<h4 style="text-align: center;">شركة ليبيا للتامين <br/> الإدارة العامة <br/>عقد إيجار <br/>رقم ('.$contrat["id"].') لسنة (2022)</h4>
        		<br/><br/>
                <div>
                إنه في تاريخ '. date("Y/m/d") .'   م الموافق
                
                /1443 هـ بمدينة طرابلس تم الاتفاق بين كل من
 : <br/> <br/>             
                1- شركة ليبيا للتأمين شركة مساهمة ليبية مقرها الرئيسي مدينة طرابلس شارع صنعاء المتفرع من شارع الاستقلال عمارة الأمان، ص.ب: 2438 -80054، بريد مصور 218-4444178 البريد الإلكتروني 
               </div>
               <div>  <span> info_mus@libtamin.ly - </span>
               طرابلس ليبيا، ويمثلها في التوقيع على هذا العقد السيد/ عز الدين علي بن حمیده، بصفته مدير إدارة الاستثمار والمخول بالتوقيع على هذا العقد من قبل مدير عام الشركة. ويشار إليها

فيما بعد بـ
<b> (الطرف الأول)</b>

                </div>
                <div>
                2 - شركة <span>'.$contrat["users"]["buildings"]["building_name"].'</span> والكائن مقره الرئيسي بمدينة مصراته هاتف <span>'.$contrat["users"]["buildings"]["building_company_phone"].'</span> . ويمثله في التوقيع على هذا العقد السيد/ <span>'.$contrat["tenant_name"].'</span> بصفته Tenant . بريد الكتروني <span>'.$contrat["users"]["email"].'</span>  نقال

ويشار إليه في العقد بـ
<b> (الطرف الثاني) </b>.

                </div><br/>
                <h4 style="text-align: center;">تمهید</h4>
                <div>
                تأسيسا على شرعية حيازة وانتفاع الطرف الأول ورغبته في إيجار العقار المملوك له والكائن بعمارة ذات الرمال مصراته، وهو عبارة عن شقة بالدور <span>'.$unit["floors"]["floor_name"].'</span>  البرج <span>'.$unit["types"]["unit_type"].'</span>  تحت رقم <span>'.$unit["floors"]["floor_num"].'</span>  بمساحة إجمالية <span>'.$unit["floors"]["floor_area"].'</span> م تتكون من عدد <span>'.$unit["unit_roomnumber"].'</span>  حجرات وعدد حمامين ومطبخ وحيث إن الطرف الثاني يرغب في إيجار العقار الموصوف كمقر إداري لممارسة أنشطته وفقاً للتشريعات النافدة، فقد اجتمع الطرفان في مجلس هذا العقد وهما بأتم الأوصاف المطلوبة شرعاً وقانوناً
لغرض توثيق عقد إيجار فيما بينهما تمثلت أحكامه على النحو التالي:
                </div><br/>
                <h4 style="text-align: center;">مادة (1)</h4>
                <div>
                يعتبر التمهيد السابق جزء لا يتجزا من هذا العقد وياخذ أحكامه ويقرأ معه
                </div>
                <br/>
                <h4 style="text-align: center;">مادة (2)<br/>ملكية العقار
                </h4>
                <div>
                يقر الطرف الأول بأنه يملك العقار موضوع هذا العقد والسابق وصفه في التمهيد ملكية هادئة ومستقرة ولا ينازعه فيه أحد وأنه تحت حوزته وتصرفه ولم يسبق له التصرف فيه للغير، وغير معمل باية أثقال أو أحباء قانونية.
                </div>
                <br/>
                <h4 style="text-align: center;">مادة (3)<br/>تسليم العقار
                </h4>
                <div>
                يلتزم الطرف الأول وبمجرد التوقيع على هذا العقد أن يسلم الطرف الثاني العين المنتفع بها في حالة تصلح معها لأن تفي بما أهدت له من المنفعة وخالية من الشواغل والاشخاص، وفقا لما تم الاتفاق عليه في هذا المقد.
                 </div>
                 <br/>
                 <h4 style="text-align: center;">مادة (4)<br/> قيمة الانتفاع
                 </h4>
                 <div>
                 يلتزم الطرف الثاني بأن يدفع شهرياً إلى الطرف الأول مبلغا وقدره (<span>'.$contrat["contract_rent_per_period"].'</span>) دل فقط لا غير مقابل الانتفاع بالعين المؤجرة على أن تدفع قيمة (<span>'.$contrat["contract_advance"].'</span>)  دل مقدماً .
                  </div>
                ';

      

        PDF::SetTitle('contract PDF');
        PDF::AddPage();
        $html_content .='  <br/>
        <h4 style="text-align: center;">مادة (5)<br/> مدة الانتفاع
        </h4>
        <div>
        اتفق الطرفان على أن تكون مدة الانتفاع بالعين محل العقد خمسة سنوات اعتبارا من <span>'.date_format($contrat["contract_date"],"Y/m/d").'</span>م إلى <span>'.str_replace('00:00:00', '', $contrat["contract_end_time"]).'</span> م ، وتجدد لمدة مماثلة وذلك باتفاق الطرفين
        </div>
        <br/>
        <h4 style="text-align: center;">مادة (6)<br/> التزامات الطرف الثاني
        </h4>
        <ol>
        <li>
         يلتزم الطرف الثاني بأن يستعمل العين محل العقد في الغرض الموضح في التمهيد ولا يجوز له استعمالها لأي غرض آخر إلا بعد الحصول على الموافقة الكتابية من الطرف الأول. 
        </li>
        <li>
        عدم تأجير العين محل العقد من الباطن أو التنازل عنها للغير إلا بعد الموافقة الكتابية من الطرف الأول. 
        </li>
        <li>
         يلتزم الطرف الثاني بإجراء الترميمات الضرورية لحفظ العين محل العقد وملحقاتها من الهلاك والتلف الناشئ عن الاستعمال اليومي وتسليمها في حالة جيدة عند انتهاء العقد بمثل الحالة التي سلمت بها عند

        بداية سريان العقد.
        </li>
        <li>
         يلتزم الطرف الثاني بالسماح للأشخاص المحولين من قبل الطرف الأول بدخول العين محل العقد خلال ساعات العمل الرسمي أو في أي وقت مناسب آخر يحدده الطرف الثاني للاطلاع على حالتها أو حصر ملحقاتها والتأكد من حسن استعماله لها شريطة عدم إعاقة سير الأعمال الخاصة بالطرف الثاني وإثبات

        صفة المخول كتابة.
        </li>
        <li>
        إخطار الطرف الأول كتابيا بكل ما يلحق العقار من أضرار مهما كان مصدرها وكذلك الإخطارات

        المتعلقة بالعقار حال استلامه.

        </li>
        <li>
        يلتزم الطرف الثاني بعدم إحداث تعديلات أو إضافات بمحل العقد مثل شبكات الكهرباء او اندار الحريق او شبكات الاتصالات وغيرها من التعديلات إلا بعد احد الموافقة الكتابية من الطرف الاول وفي حالة إخلاله بهذا الالتزام يجوز للمالك إلزامه بإعادة العين محل العقد إلى الحالة التي كانت عليها إثناء استلامه

        لها مع إلزامه بالتعويض  
        </li>
        </ol>
        <br/>
        <h4 style="text-align: center;">مادة (7)<br/> التسليم والاستلام
        </h4>
        <div>
        يقر الطرف الثاني بأنه استلم العين محل العقد وملحقاته في حالة جيدة وخالية من الشوا والأشخاص

        وصالحة للاستعمال وفقا للغرض المراد الانتفاع لها من قبله
                </div>
                <br/>
                <h4 style="text-align: center;">مادة (8)<br/> فسخ العقد
                </h4>
                <div>
        
                يحق للطرف الأول فسخ العقد ومطالبة الطرف الثاني بإخلاء العين المؤجرة ولو قبل انتهاء مدة الايجار في حال

                تحقق إحدى الحالات الآتية:
                
                </div>
                <ol>
                <li>عدم قيام الطرف الثاني بوفاء الأجرة المستحقة عليه بموجب عقد الإيجار نظير انتفاعه بالعين المؤجرة

                خلال شهر من تاريخ التنبيه عليه بذلك بكتاب رسمي.</li>
                <li>إذا قام الطرف الثاني بتأجير العين المؤجرة من الباطن أو التنازل عنها للغير بدون إذن كتابي صريح من

                الطرف الأول.
                </li>
                <li>إذا استعمل الطرف الثاني العين المؤجرة أو سمح باستعمالها بطريقة تنافي شروط الإيجار المعقولة أو

                تضر بمصلحة الطرف الأول.
                </li>
                <li>إذا ثبت أن العين المؤجرة قد أصبحت آيلة للسقوط أو يخشى منها على سلامة المؤجرين ، أو في حالة عزم الطرف الأول هدم العين المؤجرة لإعادة بنائها مجددا، على أن يمنح الطرف الأول مهلة كافية للطرف الثاني لسحب كافة المنقولات والمحتويات التي سبق وضعها بالعقار، وأن يلتزم الطرف الأول

                بترجيع ما تم دفعه من أجرة مقدمة غير مستحقة وأن يعيد له قيمة الضمان دون نقص.</li>

                </ol><br/><br/><br/><br/>';
        PDF::Ln(3);
        $html_content .='
        <div>
        
        كما يحق للطرف الثاني فسخ العقد قبل انتهاء مدته في الحالات التالية: 
        
       
        <ol>

        <li>إذا أخل الطرف الأول بأحد الالتزامات المترتبة عليه بموجب هذا العقد أو المفروضة بموجب القانون.</li>
        <li>إذا قرر الطرف الثاني إنهاء العقد لأي سبب يرجع إلى تقديره الخاص وذلك شريطة إخطار الطرف الأول

        بثلاثة أشهر على الأقل.
        </li>

        </ol>
        </div>
        <br/>
        <h4 style="text-align: center;">مادة (9)<br/> سحب المنقولات
        </h4>
        <div>
        يحق للطرف الثاني عند انتهاء مدة العقد أو إنهائه لأي سبب كان سحب كافة المنقولات والمحتويات على حسابه الخاص التي سبق وضعها بالعقار وتسليم المبني للطرف الأول في نفس الوضعية التي كان عليها وقت التعاقد فيما عدا التلف أو التغير الناتج من الاستعمال اليومي والعادي والاستهلاكات المتعارف عليها.
        </div>
        
        <br/>
        <h4 style="text-align: center;">مادة (10)<br/> المصاريف الناشئة عن استعمال العين محل العقد 
        </h4>
        <div>
        يلتزم الطرف الثاني بسداد جميع المصاريف الناشئة عن استعماله العين محل العقد بما في ذلك مصاريف المياه والكهرباء والهاتف ، وكل الالتزامات الأخرى المباشرة التي تنشأ عن استعماله للعين محل العقد وذلك من تاريخ

        دخول هذا العقد حيز النقاد وحتى تاريخ انتهاء مدته.
        </div>
                
        <br/>
        <h4 style="text-align: center;">مادة (11)<br/> الضرائب والرسوم 
        </h4>
        <div>
        وتحمل الطرف الأول جميع الرسوم الضريبة التي يقتضيها هذا العقد.

        </div>

        <br/>
        <h4 style="text-align: center;">مادة (12)<br/> القوة القاهرة
        </h4>
        <div>
        لا يكون أي من الطرفين مسؤولا عن الإخفاق أو التأخير في القيام بأداء أي من التز ه بموجب هذا العقد إذا كان سبب الإخفاق أو التأخير خارجا عن إرادته وعن نطاق سيطرته (حادثة القوة القاهرة) وعلى الطرف المطالب بحادثة القوة القاهرة إخطار الطرف الآخر كتابيا عن أسباب التأخير أو التوقف ومدته وعليه اتخاذ كافة الخطوات

        المعقولة للتغلب على التأخير أو التوقف، وإذا كان الطرف المطالب بحادثة القوة القاهرة قد قام بالتزاماته بموجب
        
        هذا العقد فعندئذ يعلق الاتفاق لمدة استمرار القوة القاهرة.
        
        
        </div>
        
        <br/>
        <h4 style="text-align: center;">مادة (13)<br/> القانون الواجب التطبيق

        </h4>
        <div>
        يخضع هذا العقد في مالم يرد بشأنه نص لأحكام التشريعات النافدة ذات العلاقة والمعمول بها في ليبيا، كما يكون

        الاختصاص في فض ما قد ينشأ عنه من منازعات بين الطرفين للقضاء الليبي.
        </div>
        <br/>
        <h4 style="text-align: center;">مادة (14)<br/> عنوان المراسلة
        </h4>
        <div>
        تفق الطرفان بأن جميع الإعلانات والإخطارات التي يتحتم تبادلها بينهما لغرض تنفيذ هذا العقد ترسل عن طريق البريد العادي أو البريد الإلكتروني إلى الطرف الآخر حسب العنوان الموضح في مقدمة العقد وتكون جميع هذه المراسلات وبأي طريقة كانت سارية المفعول ومنتجة لأثارها من لحظة إرسالها.

        </div>';
        $html_content .='  <br/>
        <h4 style="text-align: center;">مادة (15)<br/>  للغة العقد
        </h4>
        <div>
        حرر هذا العقد باللغة العربية من أربع نسخ استلم كل طرف نسخة منه وسلمت الأخرى لجهات الاختصاص لإتمام

        إجراءات التنفيذ.
         </div>
         <br/>
        <h4 style="text-align: center;">مادة (16)
        </h4>
        <div>
        وقع الطرفان أدناه على هذا العقد بما يفيد اعتماده والعمل بما ورد فيه.

         </div> <br/><br/><br/><br/>
         <table width="100%" border="0" >
								<tr><td style="text-align: center;" width="50%">
                                الطرف الاول
                                <br/><br/><br/>
                                السيد / م عزالدين علي بن حميدة 
                                <br/><br/>
                                مدير إدارة الاستثمار 
                                <br/><br/>
                                شركة ليبيا للتأمين
                                </td>
								<td style="text-align: center;">
                                الطرف الثاني
                                <br/><br/><br/>
                                 السيد /
                                 <span>'.$contrat["tenant_name"].'</span>                                </td></tr>
							</table>';
        PDF::writeHTML($html_content, true, false, true, false, '');
        PDF::Output(uniqid().'contract'.$contrat["contract_id"].'.pdf', 'D');
    }
}