// Isolated fictional-only pilot: no display fallback and no general-purpose browser.
private enum IsolatedPilotCapturePolicy {
  static let bundle = "org.example.workflow.fixture"
  static let title = "Fictional Workflow Pilot"
  static func permits(bundleID: String?, windowTitle: String?, frontmostPID: Int32?,
                      ownerPID: Int32?, onScreen: Bool, matches: Int) -> Bool {
    guard let frontmostPID, let ownerPID, frontmostPID > 0, ownerPID > 0 else { return false }
    return bundleID == bundle && windowTitle == title && frontmostPID == ownerPID
      && onScreen && matches == 1
  }
}


let valid: (String?, String?, Int32?, Int32?, Bool, Int) -> Bool = { b,t,f,o,s,n in
  IsolatedPilotCapturePolicy.permits(bundleID:b, windowTitle:t, frontmostPID:f, ownerPID:o, onScreen:s, matches:n)
}
let b = IsolatedPilotCapturePolicy.bundle, t = IsolatedPilotCapturePolicy.title
let cases: [(String, Bool, Bool)] = [
 ("approved fictional window",valid(b,t,123,123,true,1),true),
 ("browser denied",valid("com.google.Chrome",t,123,123,true,1),false),
 ("private title denied",valid(b,"Private",123,123,true,1),false),
 ("missing title denied",valid(b,nil,123,123,true,1),false),
 ("unknown app denied",valid(nil,t,123,123,true,1),false),
 ("background denied",valid(b,t,123,124,true,1),false),
 ("unknown owner denied",valid(b,t,123,nil,true,1),false),
 ("unknown foreground denied",valid(b,t,nil,123,true,1),false),
 ("hidden window denied",valid(b,t,123,123,false,1),false),
 ("ambiguous matches denied",valid(b,t,123,123,true,2),false),
 ("zero windows denied",valid(b,t,123,123,true,0),false),
 ("invalid PID denied",valid(b,t,0,0,true,1),false)
]
for (name, actual, expected) in cases {
 precondition(actual == expected, name)
 print("PASS: " + name)
}
print("POLICY TESTS PASSED: \(cases.count)")
