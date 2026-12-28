# -*- coding: utf-8 -*-
"""Generate Sakinah.xcodeproj (classic pbxproj, objectVersion 56) from the folder layout."""
import hashlib, os, sys

ROOT = '/workspace/sakinah'
PROJ_DIR = os.path.join(ROOT, 'Sakinah.xcodeproj')
PRODUCT = 'Sakinah'
BUNDLE_ID = 'com.ahmed.sakinah'

def uid(key):
    return hashlib.md5(key.encode('utf-8')).hexdigest().upper()[:24]

def q(s):
    if s == '':
        return '""'
    safe = all(c.isalnum() or c in '_./' for c in s)
    return s if safe else '"%s"' % s

FILE_TYPES = {
    '.swift': 'sourcecode.swift',
    '.json': 'text.json',
    '.ttf': 'file',
    '.txt': 'text',
    '.m4a': 'file',
    '.caf': 'file',
    '.plist': 'text.plist.xml',
    '.xcassets': 'folder.assetcatalog',
}

SRC_DIRS = [
    ('App', 'Sakinah/App'),
    ('Core', 'Sakinah/Core'),
    ('Models', 'Sakinah/Models'),
    ('Views', 'Sakinah/Views'),
    ('Components', 'Sakinah/Components'),
]
RES_DIR = 'Sakinah/Resources'

lines = []
def add(s=''):
    lines.append(s)

# ---------------------------------------------------------------- collect files
swift_files = []   # (group, relpath)
for group, rel in SRC_DIRS:
    full = os.path.join(ROOT, rel)
    for name in sorted(os.listdir(full)):
        if name.endswith('.swift'):
            swift_files.append((group, rel + '/' + name))

res_files = []     # relpath
full = os.path.join(ROOT, RES_DIR)
for name in sorted(os.listdir(full)):
    if os.path.isfile(os.path.join(full, name)):
        res_files.append(RES_DIR + '/' + name)

asset_path = 'Sakinah/Assets.xcassets'
info_path = 'Sakinah/Info.plist'

PROJECT_UUID = uid('project')
TARGET_UUID = uid('target')
MAIN_GROUP = uid('group:main')
SAKINAH_GROUP = uid('group:sakinah')
PRODUCTS_GROUP = uid('group:products')
APP_PRODUCT_REF = uid('product:app')
SOURCES_PHASE = uid('phase:sources')
FRAMEWORKS_PHASE = uid('phase:frameworks')
RESOURCES_PHASE = uid('phase:resources')
PROJ_CONFIG_LIST = uid('configlist:project')
TARGET_CONFIG_LIST = uid('configlist:target')
PROJ_DEBUG = uid('config:project:debug')
PROJ_RELEASE = uid('config:project:release')
TARGET_DEBUG = uid('config:target:debug')
TARGET_RELEASE = uid('config:target:release')

group_ids = {g: uid('group:' + g) for g, _ in SRC_DIRS}
group_ids['Resources'] = uid('group:Resources')

add('// !$*UTF8*$!')
add('{')
add('\tarchiveVersion = 1;')
add('\tclasses = {')
add('\t};')
add('\tobjectVersion = 56;')
add('\tobjects = {')

# ---------------------------------------------------------------- PBXBuildFile
add('')
add('/* Begin PBXBuildFile section */')
build_files = []
for group, rel in swift_files:
    bid = uid('buildfile:' + rel)
    fid = uid('fileref:' + rel)
    build_files.append(bid)
    add('\t\t%s /* %s in Sources */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };'
        % (bid, os.path.basename(rel), fid, os.path.basename(rel)))
res_build_files = []
for rel in res_files:
    bid = uid('buildfile:' + rel)
    fid = uid('fileref:' + rel)
    res_build_files.append(bid)
    add('\t\t%s /* %s in Resources */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };'
        % (bid, os.path.basename(rel), fid, os.path.basename(rel)))
assets_bid = uid('buildfile:' + asset_path)
assets_fid = uid('fileref:' + asset_path)
add('\t\t%s /* Assets.xcassets in Resources */ = {isa = PBXBuildFile; fileRef = %s /* Assets.xcassets */; };'
    % (assets_bid, assets_fid))
add('/* End PBXBuildFile section */')

# ---------------------------------------------------------------- PBXFileReference
add('')
add('/* Begin PBXFileReference section */')
add('\t\t%s /* %s.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = %s.app; sourceTree = BUILT_PRODUCTS_DIR; };'
    % (APP_PRODUCT_REF, PRODUCT, PRODUCT))
for group, rel in swift_files:
    fid = uid('fileref:' + rel)
    name = os.path.basename(rel)
    add('\t\t%s /* %s */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = %s; sourceTree = "<group>"; };'
        % (fid, name, q(name)))
for rel in res_files:
    fid = uid('fileref:' + rel)
    name = os.path.basename(rel)
    ext = os.path.splitext(name)[1]
    ftype = FILE_TYPES.get(ext, 'file')
    add('\t\t%s /* %s */ = {isa = PBXFileReference; lastKnownFileType = %s; path = %s; sourceTree = "<group>"; };'
        % (fid, name, ftype, q(name)))
add('\t\t%s /* Assets.xcassets */ = {isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = "<group>"; };' % assets_fid)
info_fid = uid('fileref:' + info_path)
add('\t\t%s /* Info.plist */ = {isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = "<group>"; };' % info_fid)
add('/* End PBXFileReference section */')

# ---------------------------------------------------------------- PBXFrameworksBuildPhase
add('')
add('/* Begin PBXFrameworksBuildPhase section */')
add('\t\t%s /* Frameworks */ = {' % FRAMEWORKS_PHASE)
add('\t\t\tisa = PBXFrameworksBuildPhase;')
add('\t\t\tbuildActionMask = 2147483647;')
add('\t\t\tfiles = (')
add('\t\t\t);')
add('\t\t\trunOnlyForDeploymentPostprocessing = 0;')
add('\t\t};')
add('/* End PBXFrameworksBuildPhase section */')

# ---------------------------------------------------------------- PBXGroup
add('')
add('/* Begin PBXGroup section */')
add('\t\t%s = {' % MAIN_GROUP)
add('\t\t\tisa = PBXGroup;')
add('\t\t\tchildren = (')
add('\t\t\t\t%s /* Sakinah */,' % SAKINAH_GROUP)
add('\t\t\t\t%s /* Products */,' % PRODUCTS_GROUP)
add('\t\t\t);')
add('\t\t\tsourceTree = "<group>";')
add('\t\t};')

add('\t\t%s /* Sakinah */ = {' % SAKINAH_GROUP)
add('\t\t\tisa = PBXGroup;')
add('\t\t\tchildren = (')
for group, _ in SRC_DIRS:
    add('\t\t\t\t%s /* %s */,' % (group_ids[group], group))
add('\t\t\t\t%s /* Resources */,' % group_ids['Resources'])
add('\t\t\t\t%s /* Assets.xcassets */,' % assets_fid)
add('\t\t\t\t%s /* Info.plist */,' % info_fid)
add('\t\t\t);')
add('\t\t\tpath = Sakinah;')
add('\t\t\tsourceTree = "<group>";')
add('\t\t};')

for group, rel in SRC_DIRS:
    gid = group_ids[group]
    add('\t\t%s /* %s */ = {' % (gid, group))
    add('\t\t\tisa = PBXGroup;')
    add('\t\t\tchildren = (')
    for g, r in swift_files:
        if g == group:
            add('\t\t\t\t%s /* %s */,' % (uid('fileref:' + r), os.path.basename(r)))
    add('\t\t\t);')
    add('\t\t\tpath = %s;' % group)
    add('\t\t\tsourceTree = "<group>";')
    add('\t\t};')

add('\t\t%s /* Resources */ = {' % group_ids['Resources'])
add('\t\t\tisa = PBXGroup;')
add('\t\t\tchildren = (')
for rel in res_files:
    add('\t\t\t\t%s /* %s */,' % (uid('fileref:' + rel), os.path.basename(rel)))
add('\t\t\t);')
add('\t\t\tpath = Resources;')
add('\t\t\tsourceTree = "<group>";')
add('\t\t};')

add('\t\t%s /* Products */ = {' % PRODUCTS_GROUP)
add('\t\t\tisa = PBXGroup;')
add('\t\t\tchildren = (')
add('\t\t\t\t%s /* Sakinah.app */,' % APP_PRODUCT_REF)
add('\t\t\t);')
add('\t\t\tname = Products;')
add('\t\t\tsourceTree = "<group>";')
add('\t\t};')
add('/* End PBXGroup section */')

# ---------------------------------------------------------------- PBXNativeTarget
add('')
add('/* Begin PBXNativeTarget section */')
add('\t\t%s /* Sakinah */ = {' % TARGET_UUID)
add('\t\t\tisa = PBXNativeTarget;')
add('\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXNativeTarget "Sakinah" */;' % TARGET_CONFIG_LIST)
add('\t\t\tbuildPhases = (')
add('\t\t\t\t%s /* Sources */,' % SOURCES_PHASE)
add('\t\t\t\t%s /* Frameworks */,' % FRAMEWORKS_PHASE)
add('\t\t\t\t%s /* Resources */,' % RESOURCES_PHASE)
add('\t\t\t);')
add('\t\t\tbuildRules = (')
add('\t\t\t);')
add('\t\t\tdependencies = (')
add('\t\t\t);')
add('\t\t\tname = Sakinah;')
add('\t\t\tproductName = Sakinah;')
add('\t\t\tproductReference = %s /* Sakinah.app */;' % APP_PRODUCT_REF)
add('\t\t\tproductType = "com.apple.product-type.application";')
add('\t\t};')
add('/* End PBXNativeTarget section */')

# ---------------------------------------------------------------- PBXProject
add('')
add('/* Begin PBXProject section */')
add('\t\t%s /* Project object */ = {' % PROJECT_UUID)
add('\t\t\tisa = PBXProject;')
add('\t\t\tattributes = {')
add('\t\t\t\tBuildIndependentTargetsInParallel = 1;')
add('\t\t\t\tLastSwiftUpdateCheck = 1520;')
add('\t\t\t\tLastUpgradeCheck = 1520;')
add('\t\t\t\tTargetAttributes = {')
add('\t\t\t\t\t%s = {' % TARGET_UUID)
add('\t\t\t\t\t\tCreatedOnToolsVersion = 15.2;')
add('\t\t\t\t\t};')
add('\t\t\t\t};')
add('\t\t\t};')
add('\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXProject "Sakinah" */;' % PROJ_CONFIG_LIST)
add('\t\t\tcompatibilityVersion = "Xcode 14.0";')
add('\t\t\tdevelopmentRegion = ar;')
add('\t\t\thasScannedForEncodings = 0;')
add('\t\t\tknownRegions = (')
add('\t\t\t\tar,')
add('\t\t\t\ten,')
add('\t\t\t\tBase,')
add('\t\t\t);')
add('\t\t\tmainGroup = %s;' % MAIN_GROUP)
add('\t\t\tproductRefGroup = %s /* Products */;' % PRODUCTS_GROUP)
add('\t\t\tprojectDirPath = "";')
add('\t\t\tprojectRoot = "";')
add('\t\t\ttargets = (')
add('\t\t\t\t%s /* Sakinah */,' % TARGET_UUID)
add('\t\t\t);')
add('\t\t};')
add('/* End PBXProject section */')

# ---------------------------------------------------------------- PBXResourcesBuildPhase
add('')
add('/* Begin PBXResourcesBuildPhase section */')
add('\t\t%s /* Resources */ = {' % RESOURCES_PHASE)
add('\t\t\tisa = PBXResourcesBuildPhase;')
add('\t\t\tbuildActionMask = 2147483647;')
add('\t\t\tfiles = (')
for bid in res_build_files:
    add('\t\t\t\t%s,' % bid)
add('\t\t\t\t%s /* Assets.xcassets in Resources */,' % assets_bid)
add('\t\t\t);')
add('\t\t\trunOnlyForDeploymentPostprocessing = 0;')
add('\t\t};')
add('/* End PBXResourcesBuildPhase section */')

# ---------------------------------------------------------------- PBXSourcesBuildPhase
add('')
add('/* Begin PBXSourcesBuildPhase section */')
add('\t\t%s /* Sources */ = {' % SOURCES_PHASE)
add('\t\t\tisa = PBXSourcesBuildPhase;')
add('\t\t\tbuildActionMask = 2147483647;')
add('\t\t\tfiles = (')
for bid in build_files:
    add('\t\t\t\t%s,' % bid)
add('\t\t\t);')
add('\t\t\trunOnlyForDeploymentPostprocessing = 0;')
add('\t\t};')
add('/* End PBXSourcesBuildPhase section */')

# ---------------------------------------------------------------- XCBuildConfiguration
PROJECT_COMMON = '''\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;
\t\t\t\tASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;
\t\t\t\tCLANG_ANALYZER_NONNULL = YES;
\t\t\t\tCLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
\t\t\t\tCLANG_ENABLE_MODULES = YES;
\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;
\t\t\t\tCLANG_ENABLE_OBJC_WEAK = YES;
\t\t\t\tCLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;
\t\t\t\tCLANG_WARN_COMMA = YES;
\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
\t\t\t\tCLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;
\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;
\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;
\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;
\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;
\t\t\t\tCLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
\t\t\t\tCLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
\t\t\t\tCLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
\t\t\t\tCLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
\t\t\t\tCLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
\t\t\t\tCLANG_WARN_STRICT_PROTOTYPES = YES;
\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;
\t\t\t\tCLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES;
\t\t\t\tCLANG_WARN__DUPLICATE_METHOD_MATCH = YES;
\t\t\t\tCOPY_PHASE_STRIP = NO;
\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;
\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu17;
\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;
\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;
\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
\t\t\t\tGCC_WARN_UNDECLARED_SELECTOR = YES;
\t\t\t\tGCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;
\t\t\t\tGCC_WARN_UNUSED_VARIABLE = YES;
\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 17.0;
\t\t\t\tLOCALIZATION_PREFERS_STRING_CATALOGS = YES;
\t\t\t\tMTL_FAST_MATH = YES;
\t\t\t\tSDKROOT = iphoneos;
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
'''

TARGET_COMMON = '''\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
\t\t\t\tASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
\t\t\t\tCODE_SIGN_STYLE = Automatic;
\t\t\t\tCURRENT_PROJECT_VERSION = 1;
\t\t\t\tDEVELOPMENT_ASSET_PATHS = "";
\t\t\t\tENABLE_PREVIEWS = YES;
\t\t\t\tGENERATE_INFOPLIST_FILE = NO;
\t\t\t\tINFOPLIST_FILE = Sakinah/Info.plist;
\t\t\t\tINFOPLIST_KEY_CFBundleDisplayName = "سكينة";
\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (
\t\t\t\t\t"$(inherited)",
\t\t\t\t\t"@executable_path/Frameworks",
\t\t\t\t);
\t\t\t\tMARKETING_VERSION = 1.0;
\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.ahmed.sakinah;
\t\t\t\tPRODUCT_NAME = "$(TARGET_NAME)";
\t\t\t\tSUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
\t\t\t\tSUPPORTS_MACCATALYST = NO;
\t\t\t\tSUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD = NO;
\t\t\t\tSWIFT_EMIT_LOC_STRINGS = YES;
\t\t\t\tSWIFT_VERSION = 5.0;
\t\t\t\tTARGETED_DEVICE_FAMILY = "1,2";
'''

add('')
add('/* Begin XCBuildConfiguration section */')
add('\t\t%s /* Debug */ = {' % PROJ_DEBUG)
add('\t\t\tisa = XCBuildConfiguration;')
add('\t\t\tbuildSettings = {')
add(PROJECT_COMMON + '\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;\n\t\t\t\tENABLE_TESTABILITY = YES;\n\t\t\t\tGCC_DYNAMIC_NO_PIC = NO;\n\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;\n\t\t\t\tGCC_PREPROCESSOR_DEFINITIONS = (\n\t\t\t\t\t"DEBUG=1",\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t);\n\t\t\t\tMTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;\n\t\t\t\tONLY_ACTIVE_ARCH = YES;\n\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";\n\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";')
add('\t\t\t};')
add('\t\t\tname = Debug;')
add('\t\t};')
add('\t\t%s /* Release */ = {' % PROJ_RELEASE)
add('\t\t\tisa = XCBuildConfiguration;')
add('\t\t\tbuildSettings = {')
add(PROJECT_COMMON + '\t\t\t\tDEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";\n\t\t\t\tENABLE_NS_ASSERTIONS = NO;\n\t\t\t\tMTL_ENABLE_DEBUG_INFO = NO;\n\t\t\t\tSWIFT_COMPILATION_MODE = wholemodule;\n\t\t\t\tVALIDATE_PRODUCT = YES;')
add('\t\t\t};')
add('\t\t\tname = Release;')
add('\t\t};')
add('\t\t%s /* Debug */ = {' % TARGET_DEBUG)
add('\t\t\tisa = XCBuildConfiguration;')
add('\t\t\tbuildSettings = {')
add(TARGET_COMMON + '\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;')
add('\t\t\t};')
add('\t\t\tname = Debug;')
add('\t\t};')
add('\t\t%s /* Release */ = {' % TARGET_RELEASE)
add('\t\t\tisa = XCBuildConfiguration;')
add('\t\t\tbuildSettings = {')
add(TARGET_COMMON)
add('\t\t\t};')
add('\t\t\tname = Release;')
add('\t\t};')
add('/* End XCBuildConfiguration section */')

# ---------------------------------------------------------------- XCConfigurationList
add('')
add('/* Begin XCConfigurationList section */')
add('\t\t%s /* Build configuration list for PBXProject "Sakinah" */ = {' % PROJ_CONFIG_LIST)
add('\t\t\tisa = XCConfigurationList;')
add('\t\t\tbuildConfigurations = (')
add('\t\t\t\t%s /* Debug */,' % PROJ_DEBUG)
add('\t\t\t\t%s /* Release */,' % PROJ_RELEASE)
add('\t\t\t);')
add('\t\t\tdefaultConfigurationIsVisible = 0;')
add('\t\t\tdefaultConfigurationName = Release;')
add('\t\t};')
add('\t\t%s /* Build configuration list for PBXNativeTarget "Sakinah" */ = {' % TARGET_CONFIG_LIST)
add('\t\t\tisa = XCConfigurationList;')
add('\t\t\tbuildConfigurations = (')
add('\t\t\t\t%s /* Debug */,' % TARGET_DEBUG)
add('\t\t\t\t%s /* Release */,' % TARGET_RELEASE)
add('\t\t\t);')
add('\t\t\tdefaultConfigurationIsVisible = 0;')
add('\t\t\tdefaultConfigurationName = Release;')
add('\t\t};')
add('/* End XCConfigurationList section */')

add('\t};')
add('\trootObject = %s /* Project object */;' % PROJECT_UUID)
add('}')

os.makedirs(PROJ_DIR, exist_ok=True)
with open(os.path.join(PROJ_DIR, 'project.pbxproj'), 'w', encoding='utf-8') as f:
    f.write('\n'.join(lines) + '\n')

# ---------------------------------------------------------------- shared scheme
scheme_dir = os.path.join(PROJ_DIR, 'xcshareddata', 'xcschemes')
os.makedirs(scheme_dir, exist_ok=True)
scheme = '''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "1520" version = "1.7">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "%s"
               BuildableName = "Sakinah.app"
               BlueprintName = "Sakinah"
               ReferencedContainer = "container:Sakinah.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "%s"
            BuildableName = "Sakinah.app"
            BlueprintName = "Sakinah"
            ReferencedContainer = "container:Sakinah.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "%s"
            BuildableName = "Sakinah.app"
            BlueprintName = "Sakinah"
            ReferencedContainer = "container:Sakinah.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
''' % (TARGET_UUID, TARGET_UUID, TARGET_UUID)
with open(os.path.join(scheme_dir, 'Sakinah.xcscheme'), 'w', encoding='utf-8') as f:
    f.write(scheme)

# ---------------------------------------------------------------- workspace data
ws_dir = os.path.join(PROJ_DIR, 'project.xcworkspace')
os.makedirs(ws_dir, exist_ok=True)
with open(os.path.join(ws_dir, 'contents.xcworkspacedata'), 'w', encoding='utf-8') as f:
    f.write('<?xml version="1.0" encoding="UTF-8"?>\n<Workspace\n   version = "1.0">\n   <FileRef\n      location = "self:">\n   </FileRef>\n</Workspace>\n')

print('wrote project with', len(swift_files), 'swift files and', len(res_files) + 1, 'resources')
