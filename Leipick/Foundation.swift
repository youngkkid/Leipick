import SwiftUI
import Foundation

struct Record: Identifiable, Codable, Hashable {
 var id = UUID()
 var name: String
 var note: String = ""
 var numbers: [Double]
 var tags: [String] = []
 var touched = Date()
 var anchor = Date()
 var count: Int = 0
}

struct Ledger: Codable {
 var entries: [Record] = []
 var created = 0
 var marked = 0
 var onboarded = false
}

@MainActor final class Studio: ObservableObject {
 @Published private(set) var ledger: Ledger
 @Published var warning: String?
 let file: URL
 private var locked = false
 init(file: URL? = nil) {
  self.file = file ?? URL.applicationSupportDirectory.appending(path: "workshop-v1.json")
  ledger = Ledger()
  if FileManager.default.fileExists(atPath:self.file.path) {
   do {
    let candidate = try JSONDecoder().decode(Ledger.self,from:Data(contentsOf:self.file))
    guard candidate.created >= 0, candidate.marked >= 0, Set(candidate.entries.map(\.id)).count == candidate.entries.count,
     candidate.entries.allSatisfy({ row in row.count >= 0 && row.numbers.count == recordFields.count && zip(recordFields,row.numbers).allSatisfy { field, v in field.bounds.contains(v) && (!field.whole || v.rounded() == v) } }) else { throw CocoaError(.fileReadCorruptFile) }
    ledger = candidate
   }
   catch { locked = true; warning = "Your saved file could not be opened. No existing data has been replaced." }
  }
 }
 @discardableResult func change(_ update:(inout Ledger)->Void)->Bool {
  guard !locked else { return false }
  var next=ledger; update(&next)
  do { try FileManager.default.createDirectory(at:file.deletingLastPathComponent(),withIntermediateDirectories:true)
   try JSONEncoder().encode(next).write(to:file,options:.atomic); ledger=next; return true
  } catch { warning = "The change could not be saved. Check free space and try again.";return false }
 }
 @discardableResult func save(_ r:Record)->Bool {
  change { l in var r=r;r.touched=Date();if let i=l.entries.firstIndex(where:{$0.id==r.id}) {l.entries[i]=r} else {l.entries.insert(r,at:0);l.created+=1} }
 }
 func delete(_ id:UUID){_ = change{$0.entries.removeAll{$0.id==id}}}
 func mark(_ id:UUID){_ = change{ l in if let i=l.entries.firstIndex(where:{$0.id==id}){l.entries[i].count+=1;l.entries[i].touched=Date();l.marked+=1} }}
 func entry(_ id:UUID)->Record?{ledger.entries.first{$0.id==id}}
}
extension Color {init(hex:UInt32) {self.init(red:Double((hex>>16)&255)/255,green:Double((hex>>8)&255)/255,blue:Double(hex&255)/255)}}
struct Theme {
 var name:String;var symbol:String;var eyebrow:String;var slogan:String;var intro:String
 var ink:Color;var paper:Color;var pop:Color;var wash:Color
}
struct IntroView: View {
 let t:Theme;let begin:()->Void;var demo:(()->Void)?=nil
 @Environment(\.accessibilityReduceMotion) var quiet;@State var revealed=false
 var body:some View {
  ScrollView{VStack(alignment:.leading,spacing:22){
   Image(systemName:t.symbol).font(.system(size:58,weight:.medium)).foregroundStyle(t.ink).frame(width:112,height:112).background(t.pop,in:RoundedRectangle(cornerRadius:26)).padding(.top,40).accessibilityHidden(true)
   Text(t.eyebrow.uppercased()).font(.caption.monospaced().bold()).tracking(2)
   Text(t.name).font(.system(size:54,weight:.black,design:.rounded)).minimumScaleFactor(0.65)
   Text(t.slogan).font(.largeTitle.bold());Text(t.intro).font(.title3).fixedSize(horizontal:false,vertical:true)
   Button("Get started",action:begin).buttonStyle(.borderedProminent).tint(t.ink).foregroundStyle(t.paper).controlSize(.large).accessibilityIdentifier("begin")
   #if DEBUG
   if let demo { Button("Try with sample data",action:demo).buttonStyle(.bordered).accessibilityIdentifier("debugSamples") }
   #endif
  }.frame(maxWidth:560,alignment:.leading).padding(26).opacity(revealed ? 1:0.3)}
  .frame(maxWidth:.infinity,maxHeight:.infinity).foregroundStyle(t.ink).background(t.paper)
  .onAppear{withAnimation(quiet ? nil:.easeOut(duration:0.35)){revealed=true}}
 }
}
struct Splash: View {
 let t:Theme;@Environment(\.accessibilityReduceMotion) var quiet;@State var reveal=false
 var body:some View{ZStack{t.ink.ignoresSafeArea();VStack(spacing:18){Image(systemName:t.symbol).font(.system(size:52)).foregroundStyle(t.pop).scaleEffect(reveal ? 1:0.7); Text(t.name).font(.largeTitle.bold()).foregroundStyle(t.paper)}}.onAppear{withAnimation(quiet ? nil:.spring(duration:0.42)){reveal=true}}}
}
struct StudioAppRoot<Home:View>:View {
 @StateObject var store=Studio();@State private var splash=true
 let theme:Theme;@ViewBuilder let home:()->Home
 @ViewBuilder private var welcome:some View {
 #if DEBUG
 IntroView(t:theme,begin:{_=store.change{$0.onboarded=true}},demo:{_=store.change{l in l.onboarded=true;l.entries=[demoRecord()];l.created=1}})
 #else
 IntroView(t:theme,begin:{_=store.change{$0.onboarded=true}})
 #endif
 }
 var body:some View{Group{if splash{Splash(t:theme)}else if !store.ledger.onboarded{welcome}else{home()}}.environmentObject(store).preferredColorScheme(.light)
 .tint(theme.ink).task{try? await Task.sleep(for:.milliseconds(500));splash=false}
 .alert("Storage notice",isPresented:Binding(get:{store.warning != nil},set:{if !$0{store.warning=nil}})){Button("OK"){store.warning=nil}}message:{Text(store.warning ?? "")}}
}
struct SheetTitle:View {let eyebrow:String;let title:String
 var body:some View{VStack(alignment:.leading,spacing:5){Text(eyebrow.uppercased()).font(.caption.monospaced().weight(.medium)).tracking(1.7);Text(title).font(.system(.largeTitle,design:.serif,weight:.bold))}.frame(maxWidth:.infinity,alignment:.leading)}}
struct Milestones:View {
 @EnvironmentObject var s:Studio;let t:Theme;let noun:String;let action:String
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:20){SheetTitle(eyebrow:t.name,title:"Milestones")
 ForEach(Array([(1,s.ledger.created,"First "+noun),(3,s.ledger.created,"Three "+noun+" records"),(5,s.ledger.marked,action)].enumerated()),id:\.offset){_,m in
 VStack(alignment:.leading,spacing:8){Label(m.2,systemImage:m.1>=m.0 ? "seal.fill":"seal").font(.headline);ProgressView(value:Double(min(m.1,m.0)),total:Double(m.0)).tint(t.ink);Text("\(min(m.1,m.0)) of \(m.0)").font(.caption.monospaced())}.padding(16).background(t.wash,in:RoundedRectangle(cornerRadius:15))}}.padding()}.background(t.paper).foregroundStyle(t.ink)}}
struct Preferences:View{
 let t:Theme;let noun:String;let action:String
 @AppStorage("showGuides") private var guides=true
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:20){SheetTitle(eyebrow:t.name,title:"Settings")
 Toggle("Show guidance in editors",isOn:$guides).padding().background(t.wash,in:RoundedRectangle(cornerRadius:14))
 NavigationLink{Milestones(t:t,noun:noun,action:action)}label:{Label("Milestones",systemImage:"seal").frame(maxWidth:.infinity,alignment:.leading)}.accessibilityIdentifier("awards")
 NavigationLink{PrivacyView().navigationTitle("Privacy policy").navigationBarTitleDisplayMode(.inline)}label:{Label("Privacy policy",systemImage:"hand.raised").frame(maxWidth:.infinity,alignment:.leading)}
 Text("Offline by design. Your records stay on this device.").font(.footnote)
 }.padding(22)}.background(t.paper).foregroundStyle(t.ink)}}
struct ActionTile:View{
 let title:String;let detail:String;let symbol:String;let t:Theme
 var body:some View{HStack(spacing:12){Image(systemName:symbol).font(.title3).frame(width:32);VStack(alignment:.leading){Text(title).font(.headline);Text(detail).font(.caption)};Spacer();Image(systemName:"chevron.right").font(.caption)}.padding(14).foregroundStyle(t.ink).background(t.wash,in:RoundedRectangle(cornerRadius:14)).contentShape(Rectangle())}}
struct Metric:View{let title:String;let value:String;var body:some View{VStack(alignment:.leading,spacing:3){Text(value).font(.title2.monospacedDigit().bold());Text(title).font(.caption)}.frame(maxWidth:.infinity,alignment:.leading)}}
func f(_ d:Double,_ decimal:Int=1)->String {d.formatted(.number.locale(Locale(identifier:"en_US")).precision(.fractionLength(0...decimal)))}

