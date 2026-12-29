#if DEBUG
import SwiftUI
func demoRecord()->Record {Record(name:"Workshop stool",note:"Check the underside for old repairs.",numbers:recordFields.map{$0.initial})}
@MainActor private func previewStore()->Studio { let s=Studio(file:URL.temporaryDirectory.appending(path:UUID().uuidString+".json"));_=s.save(demoRecord());return s }
#Preview("Record workspace") { let s=previewStore();return NavigationStack{InspectionDetail(id:s.ledger.entries[0].id)}.environmentObject(s) }
#Preview("Settings") { NavigationStack{Preferences(t:it,noun:"inspection",action:"Five inspection checks")}.environmentObject(previewStore()) }
#Preview("Achievements") { Milestones(t:it,noun:"inspection",action:"Five inspection checks").environmentObject(previewStore()) }
#Preview("Input form") { EntryEditor("New record","",t:it,specs:recordFields).environmentObject(previewStore()) }
#endif
