#!/usr/bin/env python3
"""Add Legacy/Modern UI test targets and shared schemes to LegacySmoke.xcodeproj."""
from pathlib import Path
import textwrap

ROOT = Path(__file__).resolve().parents[1]
PBX = ROOT / "legacyIntegration" / "LegacySmoke.xcodeproj" / "project.pbxproj"
SCHEMES_DIR = ROOT / "legacyIntegration" / "LegacySmoke.xcodeproj" / "xcshareddata" / "xcschemes"
SCHEMES_DIR.mkdir(parents=True, exist_ok=True)

text = PBX.read_text()
if "LegacySmokeUITests" in text:
    print("UI test targets already present")
else:
    additions = textwrap.dedent(
        """
\t\tE10000010000000000000001 /* LegacyInputUITests.swift in Sources */ = {isa = PBXBuildFile; fileRef = E20000010000000000000001 /* LegacyInputUITests.swift */; };
\t\tE10000020000000000000002 /* ModernInputUITests.swift in Sources */ = {isa = PBXBuildFile; fileRef = E20000020000000000000002 /* ModernInputUITests.swift */; };
\t\tE10000030000000000000003 /* AdLifecycleStateTracker.swift in Sources */ = {isa = PBXBuildFile; fileRef = E20000030000000000000003 /* AdLifecycleStateTracker.swift */; };
\t\tE10000040000000000000004 /* AdLifecycleStateTracker.swift in Sources */ = {isa = PBXBuildFile; fileRef = E20000030000000000000003 /* AdLifecycleStateTracker.swift */; };
"""
    )
    text = text.replace("/* End PBXBuildFile section */", additions + "/* End PBXBuildFile section */")

    file_refs = textwrap.dedent(
        """
\t\tE20000010000000000000001 /* LegacyInputUITests.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = LegacyInputUITests.swift; sourceTree = "<group>"; };
\t\tE20000020000000000000002 /* ModernInputUITests.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ModernInputUITests.swift; sourceTree = "<group>"; };
\t\tE20000030000000000000003 /* AdLifecycleStateTracker.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = AdLifecycleStateTracker.swift; sourceTree = "<group>"; };
\t\tE30000010000000000000001 /* LegacySmokeUITests.xctest */ = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = LegacySmokeUITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };
\t\tE30000020000000000000002 /* ModernSmokeUITests.xctest */ = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = ModernSmokeUITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };
"""
    )
    text = text.replace("/* End PBXFileReference section */", file_refs + "/* End PBXFileReference section */")

    frameworks = textwrap.dedent(
        """
\t\tE40000010000000000000001 /* Frameworks */ = {
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t};
\t\tE40000020000000000000002 /* Frameworks */ = {
\t\t\tisa = PBXFrameworksBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t};
"""
    )
    text = text.replace("/* End PBXFrameworksBuildPhase section */", frameworks + "/* End PBXFrameworksBuildPhase section */")

    text = text.replace(
        "D20000020000000000000002 /* InputProbeInstaller.swift */,",
        "D20000020000000000000002 /* InputProbeInstaller.swift */,\n\t\t\t\tE20000030000000000000003 /* AdLifecycleStateTracker.swift */,",
    )
    text = text.replace(
        "C30000010000000000000001 /* BidinfluenceSDKAppLovinTestApp.app */,",
        "C30000010000000000000001 /* BidinfluenceSDKAppLovinTestApp.app */,\n\t\t\t\tE30000010000000000000001 /* LegacySmokeUITests.xctest */,\n\t\t\t\tE30000020000000000000002 /* ModernSmokeUITests.xctest */,",
    )
    text = text.replace(
        "D30000010000000000000001 /* Shared */,",
        "E50000010000000000000001 /* BidinfluenceSmokeUITests */,\n\t\t\t\tD30000010000000000000001 /* Shared */,",
    )

    ui_group = textwrap.dedent(
        """
\t\tE50000010000000000000001 /* BidinfluenceSmokeUITests */ = {
\t\t\tisa = PBXGroup;
\t\t\tchildren = (
\t\t\t\tE20000010000000000000001 /* LegacyInputUITests.swift */,
\t\t\t\tE20000020000000000000002 /* ModernInputUITests.swift */,
\t\t\t);
\t\t\tpath = BidinfluenceSmokeUITests;
\t\t\tsourceTree = "<group>";
\t\t};
"""
    )
    text = text.replace("/* End PBXGroup section */", ui_group + "/* End PBXGroup section */")

    targets = textwrap.dedent(
        """
\t\tE60000010000000000000001 /* LegacySmokeUITests */ = {
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = E80000010000000000000001 /* Build configuration list for PBXNativeTarget "LegacySmokeUITests" */;
\t\t\tbuildPhases = (
\t\t\t\tE70000010000000000000001 /* Sources */,
\t\t\t\tE40000010000000000000001 /* Frameworks */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\tE90000010000000000000001 /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = LegacySmokeUITests;
\t\t\tproductName = LegacySmokeUITests;
\t\t\tproductReference = E30000010000000000000001 /* LegacySmokeUITests.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.ui-testing";
\t\t};
\t\tE60000020000000000000002 /* ModernSmokeUITests */ = {
\t\t\tisa = PBXNativeTarget;
\t\t\tbuildConfigurationList = E80000020000000000000002 /* Build configuration list for PBXNativeTarget "ModernSmokeUITests" */;
\t\t\tbuildPhases = (
\t\t\t\tE70000020000000000000002 /* Sources */,
\t\t\t\tE40000020000000000000002 /* Frameworks */,
\t\t\t);
\t\t\tbuildRules = (
\t\t\t);
\t\t\tdependencies = (
\t\t\t\tE90000020000000000000002 /* PBXTargetDependency */,
\t\t\t);
\t\t\tname = ModernSmokeUITests;
\t\t\tproductName = ModernSmokeUITests;
\t\t\tproductReference = E30000020000000000000002 /* ModernSmokeUITests.xctest */;
\t\t\tproductType = "com.apple.product-type.bundle.ui-testing";
\t\t};
"""
    )
    text = text.replace("/* End PBXNativeTarget section */", targets + "/* End PBXNativeTarget section */")

    text = text.replace(
        "C60000010000000000000001 /* BidinfluenceSDKAppLovinTestApp */,",
        "C60000010000000000000001 /* BidinfluenceSDKAppLovinTestApp */,\n\t\t\t\tE60000010000000000000001 /* LegacySmokeUITests */,\n\t\t\t\tE60000020000000000000002 /* ModernSmokeUITests */,",
    )

    sources = textwrap.dedent(
        """
\t\tE70000010000000000000001 /* Sources */ = {
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\tE10000010000000000000001 /* LegacyInputUITests.swift in Sources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t};
\t\tE70000020000000000000002 /* Sources */ = {
\t\t\tisa = PBXSourcesBuildPhase;
\t\t\tbuildActionMask = 2147483647;
\t\t\tfiles = (
\t\t\t\tE10000020000000000000002 /* ModernInputUITests.swift in Sources */,
\t\t\t);
\t\t\trunOnlyForDeploymentPostprocessing = 0;
\t\t};
"""
    )
    text = text.replace("/* End PBXSourcesBuildPhase section */", sources + "/* End PBXSourcesBuildPhase section */")

    text = text.replace(
        "D10000030000000000000003 /* InputProbeInstaller.swift in Sources */,",
        "D10000030000000000000003 /* InputProbeInstaller.swift in Sources */,\n\t\t\t\tE10000030000000000000003 /* AdLifecycleStateTracker.swift in Sources */,",
    )
    text = text.replace(
        "D10000040000000000000004 /* InputProbeInstaller.swift in Sources */,",
        "D10000040000000000000004 /* InputProbeInstaller.swift in Sources */,\n\t\t\t\tE10000040000000000000004 /* AdLifecycleStateTracker.swift in Sources */,",
    )

    deps = textwrap.dedent(
        """
/* Begin PBXContainerItemProxy section */
\t\tEA0000010000000000000001 /* PBXContainerItemProxy */ = {
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = A100000D0000000000000001 /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = A10000090000000000000001;
\t\t\tremoteInfo = LegacySmoke;
\t\t};
\t\tEA0000020000000000000002 /* PBXContainerItemProxy */ = {
\t\t\tisa = PBXContainerItemProxy;
\t\t\tcontainerPortal = A100000D0000000000000001 /* Project object */;
\t\t\tproxyType = 1;
\t\t\tremoteGlobalIDString = C60000010000000000000001;
\t\t\tremoteInfo = BidinfluenceSDKAppLovinTestApp;
\t\t};
/* End PBXContainerItemProxy section */

/* Begin PBXTargetDependency section */
\t\tE90000010000000000000001 /* PBXTargetDependency */ = {
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = A10000090000000000000001 /* LegacySmoke */;
\t\t\ttargetProxy = EA0000010000000000000001 /* PBXContainerItemProxy */;
\t\t};
\t\tE90000020000000000000002 /* PBXTargetDependency */ = {
\t\t\tisa = PBXTargetDependency;
\t\t\ttarget = C60000010000000000000001 /* BidinfluenceSDKAppLovinTestApp */;
\t\t\ttargetProxy = EA0000020000000000000002 /* PBXContainerItemProxy */;
\t\t};
/* End PBXTargetDependency section */
"""
    )
    text = text.replace("/* Begin XCBuildConfiguration section */", deps + "\n/* Begin XCBuildConfiguration section */")

    build_configs = textwrap.dedent(
        """
\t\tE80000030000000000000003 /* Debug */ = {
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 15.0;
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.bidinfluence.legacysmoke.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = LegacySmoke;
\t\t\t};
\t\t\tname = Debug;
\t\t};
\t\tE80000040000000000000004 /* Release */ = {
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 15.0;
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.bidinfluence.legacysmoke.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = LegacySmoke;
\t\t\t};
\t\t\tname = Release;
\t\t};
\t\tE80000050000000000000005 /* Debug */ = {
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 15.0;
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.bidinfluence.sdktestapp.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = BidinfluenceSDKAppLovinTestApp;
\t\t\t};
\t\t\tname = Debug;
\t\t};
\t\tE80000060000000000000006 /* Release */ = {
\t\t\tisa = XCBuildConfiguration;
\t\t\tbuildSettings = {
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tGENERATE_INFOPLIST_FILE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 15.0;
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.bidinfluence.sdktestapp.uitests;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
\t\t\t\tTEST_TARGET_NAME = BidinfluenceSDKAppLovinTestApp;
\t\t\t};
\t\t\tname = Release;
\t\t};
"""
    )
    text = text.replace("/* End XCBuildConfiguration section */", build_configs + "/* End XCBuildConfiguration section */")

    config_lists = textwrap.dedent(
        """
\t\tE80000010000000000000001 /* Build configuration list for PBXNativeTarget "LegacySmokeUITests" */ = {
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\tE80000030000000000000003 /* Debug */,
\t\t\t\tE80000040000000000000004 /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t};
\t\tE80000020000000000000002 /* Build configuration list for PBXNativeTarget "ModernSmokeUITests" */ = {
\t\t\tisa = XCConfigurationList;
\t\t\tbuildConfigurations = (
\t\t\t\tE80000050000000000000005 /* Debug */,
\t\t\t\tE80000060000000000000006 /* Release */,
\t\t\t);
\t\t\tdefaultConfigurationIsVisible = 0;
\t\t\tdefaultConfigurationName = Release;
\t\t};
"""
    )
    text = text.replace("/* End XCConfigurationList section */", config_lists + "/* End XCConfigurationList section */")

    PBX.write_text(text)
    print("Patched project.pbxproj with UI test targets")

legacy_scheme = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1500" version="1.7">
   <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="NO" buildForArchiving="NO" buildForAnalyzing="NO">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="A10000090000000000000001" BuildableName="LegacySmoke.app" BlueprintName="LegacySmoke" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
         </BuildActionEntry>
         <BuildActionEntry buildForTesting="YES" buildForRunning="NO" buildForProfiling="NO" buildForArchiving="NO" buildForAnalyzing="NO">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="E60000010000000000000001" BuildableName="LegacySmokeUITests.xctest" BlueprintName="LegacySmokeUITests" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES">
      <Testables>
         <TestableReference skipped="NO">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="E60000010000000000000001" BuildableName="LegacySmokeUITests.xctest" BlueprintName="LegacySmokeUITests" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="YES">
      <BuildableProductRunnable runnableDebuggingMode="0">
         <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="A10000090000000000000001" BuildableName="LegacySmoke.app" BlueprintName="LegacySmoke" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
      </BuildableProductRunnable>
   </LaunchAction>
</Scheme>
"""

modern_scheme = legacy_scheme.replace("LegacySmoke", "BidinfluenceSDKAppLovinTestApp").replace("LegacySmokeUITests", "ModernSmokeUITests").replace("E60000010000000000000001", "E60000020000000000000002").replace("A10000090000000000000001", "C60000010000000000000001")
modern_scheme = modern_scheme.replace('BuildableName="BidinfluenceSDKAppLovinTestAppUITests.xctest"', 'BuildableName="ModernSmokeUITests.xctest"')
# fix modern scheme manually
modern_scheme = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="1500" version="1.7">
   <BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="NO" buildForArchiving="NO" buildForAnalyzing="NO">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="C60000010000000000000001" BuildableName="BidinfluenceSDKAppLovinTestApp.app" BlueprintName="BidinfluenceSDKAppLovinTestApp" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
         </BuildActionEntry>
         <BuildActionEntry buildForTesting="YES" buildForRunning="NO" buildForProfiling="NO" buildForArchiving="NO" buildForAnalyzing="NO">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="E60000020000000000000002" BuildableName="ModernSmokeUITests.xctest" BlueprintName="ModernSmokeUITests" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv="YES">
      <Testables>
         <TestableReference skipped="NO">
            <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="E60000020000000000000002" BuildableName="ModernSmokeUITests.xctest" BlueprintName="ModernSmokeUITests" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration="Debug" selectedDebuggerIdentifier="Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier="Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle="0" useCustomWorkingDirectory="NO" ignoresPersistentStateOnLaunch="NO" debugDocumentVersioning="YES" debugServiceExtension="internal" allowLocationSimulation="YES">
      <BuildableProductRunnable runnableDebuggingMode="0">
         <BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="C60000010000000000000001" BuildableName="BidinfluenceSDKAppLovinTestApp.app" BlueprintName="BidinfluenceSDKAppLovinTestApp" ReferencedContainer="container:LegacySmoke.xcodeproj"/>
      </BuildableProductRunnable>
   </LaunchAction>
</Scheme>
"""

(SCHEMES_DIR / "LegacySmokeUITests.xcscheme").write_text(legacy_scheme)
(SCHEMES_DIR / "ModernSmokeUITests.xcscheme").write_text(modern_scheme)
print("Wrote shared schemes")
