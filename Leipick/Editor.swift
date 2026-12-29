import SwiftUI
struct FieldSpec {
 let label:String;let bounds:ClosedRange<Double>;let initial:Double;let whole:Bool
 init(_ label:String,_ lo:Double,_ hi:Double,_ initial:Double,_ whole:Bool=false){self.label=label;self.bounds=lo...hi;self.initial=initial;self.whole=whole}
}
struct EntryEditor:View {
 @EnvironmentObject var studio:Studio;@Environment(\.dismiss) var close
 let title:String;let hint:String;let t:Theme;let specs:[FieldSpec];let prior:Record?
 @AppStorage("showGuides") var guides=true;@State var name:String;@State var values:[String];@State var note:String
 @FocusState private var active:Bool
 init(_ title:String,_ hint:String,t:Theme,specs:[FieldSpec],prior:Record?=nil) {
 self.title=title;self.hint=hint;self.t=t;self.specs=specs;self.prior=prior
 _name=State(initialValue:prior?.name ?? "");_note=State(initialValue:prior?.note ?? "")
 _values=State(initialValue:specs.enumerated().map{i,s in let d=(prior?.numbers.indices.contains(i)==true ? prior!.numbers[i]:s.initial);return d.rounded()==d ? String(Int(d)):String(d)})
 }
 var valid:Bool { !name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty && specs.indices.allSatisfy{guard let x = val($0) else{return false};return specs[$0].bounds.contains(x) && (!specs[$0].whole || x.rounded()==x) } }
 func val(_ i:Int)->Double?{Double(values[i].trimmingCharacters(in:.whitespaces).replacingOccurrences(of:",",with:"."))}
 var body:some View{NavigationStack{ScrollView{VStack(alignment:.leading,spacing:15){
 SheetTitle(eyebrow:t.name,title:title)
 if guides{Text(hint).font(.subheadline)}
 Text("Name").font(.headline); TextField("Name",text:$name).textFieldStyle(.roundedBorder).focused($active).accessibilityIdentifier("recordName")
 ForEach(specs.indices,id:\.self){i in VStack(alignment:.leading,spacing:5){Text(specs[i].label).font(.headline);TextField(specs[i].label,text:$values[i]).keyboardType(specs[i].whole ? .numberPad:.decimalPad).textFieldStyle(.roundedBorder).focused($active).accessibilityIdentifier("value\(i)")
 if let x=val(i),!specs[i].bounds.contains(x) || (specs[i].whole && x.rounded() != x){Text("Enter \(f(specs[i].bounds.lowerBound,3)) to \(f(specs[i].bounds.upperBound,3))\(specs[i].whole ? " (whole numbers)":"").").font(.caption).foregroundStyle(.red)}}}
 Text("Notes").font(.headline);TextField("Optional notes",text:$note,axis:.vertical).lineLimit(2...5).textFieldStyle(.roundedBorder).focused($active).accessibilityIdentifier("note")
 }.padding(20)}.scrollDismissesKeyboard(.interactively).background(t.paper).foregroundStyle(t.ink).toolbar{
 ToolbarItem(placement:.cancellationAction){Button("Cancel"){close()}}
 ToolbarItem(placement:.confirmationAction){Button("Save"){var r=prior ?? Record(name:"",numbers:[]);r.name=name.trimmingCharacters(in:.whitespacesAndNewlines);r.numbers=specs.indices.compactMap{val($0)};r.note=note
 if studio.save(r){close()}}.disabled(!valid).accessibilityIdentifier("save")}
 ToolbarItemGroup(placement:.keyboard){Spacer();Button("Done"){active=false}}
 }}}
}
struct RemoveEntry:View{
 @EnvironmentObject var s:Studio;@Environment(\.dismiss) var dismiss;let record:Record;@State var ask=false
 var body:some View{Button("Delete record",role:.destructive){ask=true}.accessibilityIdentifier("remove").confirmationDialog("Delete this record?",isPresented:$ask,titleVisibility:.visible){Button("Delete permanently",role:.destructive){s.delete(record.id);dismiss()};Button("Cancel",role:.cancel){}}}
}

