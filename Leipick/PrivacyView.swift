import SwiftUI
import WebKit

/// User-facing policy reader. The offline selection never contacts the network.
struct PrivacyView: View {
 @State private var offlineOnly = false
 var body: some View {
  VStack(spacing: 0) {
   HStack {
    Button(offlineOnly ? "Online policy" : "Offline copy") { offlineOnly.toggle() }
     .buttonStyle(.bordered)
     .accessibilityIdentifier("privacyMode")
    Spacer()
   }.padding(.horizontal).padding(.vertical, 8)
   PolicyWebView(offlineOnly: offlineOnly).id(offlineOnly)
  }
 }
}

private struct PolicyWebView: UIViewRepresentable {
 let offlineOnly: Bool
 final class Coordinator: NSObject, WKNavigationDelegate {
  var configured: URL?
  let local = Bundle.main.url(forResource: "Privacy", withExtension: "html")
  private var showingFallback=false
  func offline(_ web: WKWebView) {
   guard !showingFallback, let local else { return }
   showingFallback=true
   web.loadFileURL(local,allowingReadAccessTo:local)
  }
  func webView(_ webView: WKWebView,didFailProvisionalNavigation navigation: WKNavigation!,withError error:Error){if (error as NSError).code != NSURLErrorCancelled {offline(webView)}}
  func webView(_ webView: WKWebView,didFail navigation: WKNavigation!,withError error:Error){if (error as NSError).code != NSURLErrorCancelled {offline(webView)}}
  func webView(_ webView:WKWebView,decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){
   guard let u=action.request.url else{decisionHandler(.cancel);return}
   let allowed=(u.isFileURL && u.standardizedFileURL==local?.standardizedFileURL) || (!showingFallback && u.scheme=="https" && u.host != nil && u.host==configured?.host)
   decisionHandler(allowed ? .allow:.cancel)
   if !allowed && action.targetFrame?.isMainFrame == true {offline(webView)}
  }
  func webView(_ webView: WKWebView,decidePolicyFor response: WKNavigationResponse,decisionHandler:@escaping(WKNavigationResponsePolicy)->Void) {
   if response.isForMainFrame, let http = response.response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
    decisionHandler(.cancel);offline(webView)
   } else {decisionHandler(.allow)}
  }
 }
 func makeCoordinator()->Coordinator{Coordinator()}
 func makeUIView(context:Context)->WKWebView{
  let config=WKWebViewConfiguration();config.websiteDataStore = .nonPersistent();config.defaultWebpagePreferences.allowsContentJavaScript=false
  let web=WKWebView(frame:.zero,configuration:config);let c=context.coordinator;web.navigationDelegate=c
  if !offlineOnly, let u=Bundle.main.url(forResource:"PolicyConfiguration",withExtension:"plist"),let data=try? Data(contentsOf:u),let dict=try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:String],let raw=dict["PublisherPrivacyHTTPS"],let external=URL(string:raw),external.scheme=="https",external.host != nil {c.configured=external;web.load(URLRequest(url:external,timeoutInterval:8))} else { c.offline(web) }
  return web
 }
 func updateUIView(_ uiView:WKWebView,context:Context){}
}
#Preview { PrivacyView() }
