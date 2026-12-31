{
  "$GMExtension": "",
  "%Name": "GMPDF",
  "androidactivityinject": null,
  "androidclassname": "GMPDF",
  "androidcodeinjection": "",
  "androidinject": null,
  "androidmanifestinject": null,
  "androidPermissions": [],
  "androidProps": true,
  "androidsourcedir": "",
  "author": "",
  "classname": "GMPDF",
  "copyToTargets": -1,
  "description": "Shows PDF files: pages as pictures, texts, search, links and bookmarks (PDFium inside)",
  "exportToGame": true,
  "extensionVersion": "1.0.0",
  "files": [
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": -1,
      "filename": "GMPDF.ext",
      "final": "__pdf_native_end",
      "functions": [
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_version",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_version",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_version",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_start",
          "argCount": 1,
          "args": [
            1
          ],
          "documentation": "@param {String} folder\r\n@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_start",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_start",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_state",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_state",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_state",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____pdf_native_open",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\r\n@param {Real} _arg_buffer_length\r\n@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_open",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____pdf_native_open",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_close",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} document\r\n@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_close",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_close",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_pages",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} document\r\n@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_pages",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_pages",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_size",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} document\r\n@param {Real} page\r\n@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_size",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_size",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "____pdf_native_render",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _arg_buffer\r\n@param {Real} _arg_buffer_length\r\n@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_render",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "____pdf_native_render",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_text",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} document\r\n@param {Real} page\r\n@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_text",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_text",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_search",
          "argCount": 4,
          "args": [
            2,
            2,
            1,
            2
          ],
          "documentation": "@param {Real} document\r\n@param {Real} page\r\n@param {String} words\r\n@param {Real} flags\r\n@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_search",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_search",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_links",
          "argCount": 2,
          "args": [
            2,
            2
          ],
          "documentation": "@param {Real} document\r\n@param {Real} page\r\n@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_links",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_links",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_marks",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} document\r\n@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_marks",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_marks",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_info",
          "argCount": 1,
          "args": [
            2
          ],
          "documentation": "@param {Real} document\r\n@returns {String}",
          "externalName": "__EXT_NATIVE____pdf_native_info",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_info",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 1
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__pdf_native_end",
          "argCount": 0,
          "args": [],
          "documentation": "@returns {Real}",
          "externalName": "__EXT_NATIVE____pdf_native_end",
          "help": "",
          "hidden": false,
          "kind": 4,
          "name": "__pdf_native_end",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        },
        {
          "$GMExtensionFunction": "",
          "%Name": "__GMPDF_queue_buffer",
          "argCount": 2,
          "args": [
            1,
            2
          ],
          "documentation": "@param {Pointer} _buffer_ptr\r\n@param {Real} _buffer_size",
          "externalName": "__EXT_NATIVE__GMPDF_queue_buffer",
          "help": "",
          "hidden": true,
          "kind": 4,
          "name": "__GMPDF_queue_buffer",
          "resourceType": "GMExtensionFunction",
          "resourceVersion": "2.0",
          "returnType": 2
        }
      ],
      "init": "",
      "kind": 4,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "GMPDF.js",
          "name": "GMPDF.js",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 5
        },
        {
          "$GMProxyFile": "",
          "%Name": "GMPDF.dll",
          "name": "GMPDF.dll",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 6
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMPDF.dylib",
          "name": "libGMPDF.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libGMPDF.so",
          "name": "libGMPDF.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    },
    {
      "$GMExtensionFile": "v1",
      "%Name": "",
      "constants": [],
      "copyToTargets": 194,
      "filename": "pdfium.dll",
      "final": "",
      "functions": [],
      "init": "",
      "kind": 1,
      "name": "",
      "origname": "",
      "ProxyFiles": [
        {
          "$GMProxyFile": "",
          "%Name": "libpdfium.dylib",
          "name": "libpdfium.dylib",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 1
        },
        {
          "$GMProxyFile": "",
          "%Name": "libpdfium.so",
          "name": "libpdfium.so",
          "resourceType": "GMProxyFile",
          "resourceVersion": "2.0",
          "TargetMask": 7
        }
      ],
      "resourceType": "GMExtensionFile",
      "resourceVersion": "2.0",
      "uncompress": false,
      "usesRunnerInterface": false
    }
  ],
  "gradleinject": null,
  "hasConvertedCodeInjection": true,
  "helpfile": "",
  "HTML5CodeInjection": "",
  "html5Props": false,
  "IncludedResources": [],
  "installdir": "",
  "iosCocoaPodDependencies": "",
  "iosCocoaPods": "",
  "ioscodeinjection": "",
  "iosdelegatename": "",
  "iosplistinject": "",
  "iosProps": true,
  "iosSystemFrameworkEntries": [],
  "iosThirdPartyFrameworkEntries": [
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "GMPDF.xcframework",
      "embed": 0,
      "name": "GMPDF.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    },
    {
      "$GMExtensionFrameworkEntry": "",
      "%Name": "pdfium.xcframework",
      "embed": 1,
      "name": "pdfium.xcframework",
      "resourceType": "GMExtensionFrameworkEntry",
      "resourceVersion": "2.0",
      "weakReference": false
    }
  ],
  "license": "Free, also in sold games; credit \u0022Uses GMPDF by Kaguva\u0022",
  "maccompilerflags": "",
  "maclinkerflags": "-ObjC",
  "macsourcedir": "",
  "name": "GMPDF",
  "options": [],
  "optionsFile": "options.json",
  "packageId": "",
  "parent": {
    "name": "GMPDF",
    "path": "folders/GMPDF.yy"
  },
  "productId": "",
  "resourceType": "GMExtension",
  "resourceVersion": "2.0",
  "sourcedir": "",
  "supportedTargets": -1,
  "tvosclassname": null,
  "tvosCocoaPodDependencies": "",
  "tvosCocoaPods": "",
  "tvoscodeinjection": "",
  "tvosdelegatename": null,
  "tvosmaccompilerflags": "",
  "tvosmaclinkerflags": "",
  "tvosplistinject": null,
  "tvosProps": false,
  "tvosSystemFrameworkEntries": [],
  "tvosThirdPartyFrameworkEntries": []
}