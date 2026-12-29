import SwiftUI
let it=Theme(name:"Leipick",symbol:"checkmark.seal",eyebrow:"Secondhand inspection office",slogan:"Look twice. Buy once.",intro:"Compare used finds with a weighted condition checklist. Separate the seller's price from repair costs before you make an offer.",ink:Color(hex:0x282441),paper:Color(hex:0xfff2e7),pop:Color(hex:0xe79577),wash:Color(hex:0xebdfd9))
let recordFields=[FieldSpec("Asking price · currency units",0,10000000,85),FieldSpec("Comparable clean price",0,10000000,110),FieldSpec("Expected repair cost",0,10000000,12)]
func price(_ v:Double)->String{v.formatted(.number.locale(Locale(identifier:"en_US")).precision(.fractionLength(2)))}
struct InspectionCalc{
 let r:Record;init(_ r:Record){self.r=r}
 static let checks:[(String,Int,String)] = [("Structure",30,"Check joints, seams and the load-bearing body."),("Function",30,"Try the action the object was designed to perform."),("Completeness",15,"Look for missing parts or fittings."),("Surface",10,"Inspect under light for chips, stains and wear."),("Repairability",15,"Confirm that worn parts can actually be replaced.")]
 var percent:Int{Self.checks.reduce(0){$0+(r.tags.contains($1.0) ? $1.1:0)}}
 var offer:Double{max(0,r.numbers[1]*Double(percent)/100-r.numbers[2])}
 var landed:Double{r.numbers[0]+r.numbers[2]}
}
@main struct LeipickApp:App{@UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate;var body:some Scene{WindowGroup{StudioAppRoot(theme:it){InspectionDesk()}}}}
struct InspectionDesk:View{
 @EnvironmentObject var s:Studio;@State var adding=false;@State var search=""
 var rows:[Record]{s.ledger.entries.filter{search.isEmpty || $0.name.localizedCaseInsensitiveContains(search)}}
 var body:some View{NavigationStack{ScrollView{VStack(alignment:.leading,spacing:18){
 HStack{Text("LEIPICK").font(.caption.monospaced().bold()).tracking(4);Spacer();NavigationLink{Preferences(t:it,noun:"inspection",action:"Five inspection checks")}label:{Image(systemName:"slider.horizontal.3").padding(8)}.accessibilityLabel("Settings").accessibilityIdentifier("settings")}
 Text("Inspection desk").font(.system(.largeTitle,design:.serif,weight:.heavy))
 HStack(alignment:.center){Image(systemName:"viewfinder.circle.fill").font(.system(size:57)).accessibilityHidden(true);VStack(alignment:.leading){Text("FIELD OFFICE").font(.caption.monospaced());Text("Condition over cosmetics.").font(.title2.bold())}}.foregroundStyle(it.ink).padding(18).frame(maxWidth:.infinity,alignment:.leading).background(it.pop,in:RoundedRectangle(cornerRadius:4))
 Button{adding=true}label:{Label("Open an inspection",systemImage:"plus").frame(maxWidth:.infinity).padding(8)}.buttonStyle(.borderedProminent).tint(it.ink).foregroundStyle(it.paper).accessibilityIdentifier("new")
 TextField("Filter inspections",text:$search).textFieldStyle(.roundedBorder)
 ForEach(rows){r in let a=InspectionCalc(r);NavigationLink{InspectionDetail(id:r.id)}label:{HStack{VStack(alignment:.leading){Text("DOSSIER • "+String(r.id.uuidString.prefix(4))).font(.caption.monospaced());Text(r.name).font(.headline)};Spacer();Text("\(a.percent)/100").font(.headline.monospacedDigit())}.padding(14).foregroundStyle(it.ink).background(it.wash,in:RoundedRectangle(cornerRadius:3))}.accessibilityIdentifier("entry-\(r.name)")}
 if rows.isEmpty{Text(search.isEmpty ? "No dossiers yet. Start an inspection during a viewing, then mark the checks you verified.":"No matching inspections.").font(.callout)}
 }.padding(20)}.background(it.paper).foregroundStyle(it.ink).sheet(isPresented:$adding){EntryEditor("New inspection","Keep all prices in the same currency. Your estimates are not a valuation.",t:it,specs:recordFields)}}}
}
struct InspectionDetail:View{@EnvironmentObject var s:Studio;let id:UUID;@State var edit=false
 var body:some View{ScrollView{if let r=s.entry(id){let a=InspectionCalc(r);VStack(alignment:.leading,spacing:15){SheetTitle(eyebrow:"Object dossier",title:r.name)
 HStack{Metric(title:"Verified points",value:"\(a.percent)/100");Metric(title:"Cost with repairs",value:price(a.landed))}.padding().background(it.pop,in:RoundedRectangle(cornerRadius:4))
 NavigationLink{CheckStation(id:id)}label:{ActionTile(title:"Condition checks",detail:"Five weighted evidence categories",symbol:"checklist",t:it)}.accessibilityIdentifier("tool1")
 NavigationLink{CompareFinds(id:id)}label:{ActionTile(title:"Compare finds",detail:"Line up the facts for two objects",symbol:"rectangle.split.2x1",t:it)}.accessibilityIdentifier("tool2")
 NavigationLink{OfferDesk(id:id)}label:{ActionTile(title:"Offer worksheet",detail:"Calculate a condition-adjusted ceiling",symbol:"pencil.and.list.clipboard",t:it)}.accessibilityIdentifier("tool3")
 Text("EVIDENCE NOTES").font(.caption.monospaced());Text(r.note.isEmpty ? "Use Edit to record marks, serials or other observations.":r.note);RemoveEntry(record:r)}.padding(20).toolbar{Button("Edit"){edit=true}.accessibilityIdentifier("edit")}.sheet(isPresented:$edit){EntryEditor("Edit inspection","Use the same currency for all estimates.",t:it,specs:recordFields,prior:r)}}}.background(it.paper).foregroundStyle(it.ink)}}
struct CheckStation:View{@EnvironmentObject var s:Studio;let id:UUID
 var body:some View{ScrollView{if let r=s.entry(id){VStack(alignment:.leading,spacing:14){SheetTitle(eyebrow:"Evidence station",title:"Condition checks");Text("Mark only categories that you inspected and found satisfactory. Unchecked categories earn zero, not a pass.")
 ForEach(Array(InspectionCalc.checks.enumerated()),id:\.offset){idx,k in let hit=r.tags.contains(k.0)
 Button{_=s.change{l in guard let i=l.entries.firstIndex(where:{$0.id==id}) else{return};if hit{l.entries[i].tags.removeAll{$0==k.0}}else{l.entries[i].tags.append(k.0);l.marked+=1};l.entries[i].touched=Date()}}label:{HStack(alignment:.top){Image(systemName:hit ? "checkmark.square.fill":"square");VStack(alignment:.leading,spacing:3){Text(k.0).font(.headline);Text(k.2).font(.caption)};Spacer();Text("+\(k.1)").font(.caption.monospaced().bold())}.frame(maxWidth:.infinity,alignment:.leading).padding(12).background(hit ? it.pop:it.wash,in:RoundedRectangle(cornerRadius:4))}.buttonStyle(.plain).accessibilityIdentifier("check\(idx)").accessibilityValue(hit ? "Verified":"Not verified")}
 }.padding(20)}}.background(it.paper).foregroundStyle(it.ink)}}
struct CompareFinds:View{@EnvironmentObject var s:Studio;let id:UUID;@State var other:UUID?
 var body:some View{ScrollView{if let r=s.entry(id){let others=s.ledger.entries.filter{$0.id != id};let chosen=others.first{$0.id==other} ?? others.first
 VStack(alignment:.leading,spacing:16){SheetTitle(eyebrow:"Side by side",title:"Compare finds")
 if !others.isEmpty{Picker("Compare with",selection:Binding(get:{chosen!.id},set:{other=$0})){ForEach(others){Text($0.name).tag($0.id)}}.pickerStyle(.menu)}
 else{Text("No second find yet. Your item is compared with its clean-price benchmark. Add another inspection to compare two objects.")}
 let a=InspectionCalc(r)
 HStack{Text(r.name).bold();Spacer();Text(chosen?.name ?? "Clean benchmark").bold()}.padding(12).background(it.pop)
 ForEach(Array([("Asking price",price(r.numbers[0]),price(chosen?.numbers[0] ?? r.numbers[1])),("Repair cost",price(r.numbers[2]),price(chosen?.numbers[2] ?? 0)),("Total cost",price(a.landed),price(chosen.map{InspectionCalc($0).landed} ?? r.numbers[1])),("Verified condition","\(a.percent)%",chosen.map{"\(InspectionCalc($0).percent)%"} ?? "100%")].enumerated()),id:\.offset){_,line in VStack(alignment:.leading){Text(line.0).font(.caption);HStack{Text(line.1);Spacer();Text(line.2)}.font(.title3.monospacedDigit().bold());Divider()}}
 }.padding(20)}}.background(it.paper).foregroundStyle(it.ink)}}
struct OfferDesk:View{@EnvironmentObject var s:Studio;let id:UUID
 var body:some View{ScrollView{if let r=s.entry(id){let a=InspectionCalc(r);VStack(alignment:.leading,spacing:18){SheetTitle(eyebrow:"Negotiation worksheet",title:"Offer ceiling")
 Text(price(a.offer)).font(.system(size:49,weight:.black,design:.serif)).padding().frame(maxWidth:.infinity,alignment:.leading).background(it.pop)
 Metric(title:"Comparable clean price",value:price(r.numbers[1]));Metric(title:"Condition multiplier",value:"\(a.percent)%");Metric(title:"Less expected repairs",value:price(r.numbers[2]));Divider();Text("Ceiling = clean price × verified points / 100 − repairs, floored at zero. This is your planning rule, not a professional appraisal.").font(.callout);Text(a.offer>=r.numbers[0] ? "Asking price is within your ceiling.":"Asking price exceeds the ceiling by "+price(r.numbers[0]-a.offer)+".").bold()
 }.padding(20)}}.background(it.paper).foregroundStyle(it.ink)}}
#Preview{InspectionDesk().environmentObject(Studio())}

