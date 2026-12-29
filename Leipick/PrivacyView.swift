import SwiftUI
import WebKit

/// Only this visible Settings screen may open the configured, publisher-owned
/// policy page. An empty value intentionally shows the shipped offline text.
struct PrivacyView: UIViewRepresentable {
 final class Coordinator: NSObject, WKNavigationDelegate {
  var configured: URL?
  let local = Bundle.main.url(forResource: "Privacy", withExtension: "html")
  var showingFallback=false
  func offline(_ web: WKWebView) {
   guard !showingFallback, let local else { return }
   showingFallback=true;web.loadFileURL(local,allowingReadAccessTo:local)
  }
  func webView(_ webView: WKWebView,didFailProvisionalNavigation navigation: WKNavigation!,withError error:Error){if (error as NSError).code != NSURLErrorCancelled {offline(webView)}}
  func webView(_ webView: WKWebView,didFail navigation: WKNavigation!,withError error:Error){if (error as NSError).code != NSURLErrorCancelled {offline(webView)}}
  func webView(_ webView:WKWebView,decidePolicyFor action:WKNavigationAction,decisionHandler:@escaping(WKNavigationActionPolicy)->Void){
   guard let u=action.request.url else{decisionHandler(.cancel);return}
   let allowed=(u.isFileURL && u.standardizedFileURL==local?.standardizedFileURL) || (u.scheme=="https" && u.host != nil && u.host==configured?.host)
   decisionHandler(allowed ? .allow:.cancel)
  }
 }
 func makeCoordinator()->Coordinator{Coordinator()}
 func makeUIView(context:Context)->WKWebView{
  let config=WKWebViewConfiguration();config.websiteDataStore = .nonPersistent();config.defaultWebpagePreferences.allowsContentJavaScript=false
  let web=WKWebView(frame:.zero,configuration:config);let c=context.coordinator;web.navigationDelegate=c
  if let u=Bundle.main.url(forResource:"PolicyConfiguration",withExtension:"plist"),let data=try? Data(contentsOf:u),let dict=try? PropertyListSerialization.propertyList(from:data,format:nil) as? [String:String],let raw=dict["PublisherPrivacyHTTPS"],let external=URL(string:raw),external.scheme=="https",external.host != nil {c.configured=external;web.load(URLRequest(url:external,timeoutInterval:8))} else { c.offline(web) }
  return web
 }
 func updateUIView(_ uiView:WKWebView,context:Context){}
}
#Preview { PrivacyView() }

