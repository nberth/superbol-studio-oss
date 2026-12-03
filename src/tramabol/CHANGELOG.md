# Changelog

This file lists changes that are specific to TramaBOL.

## [_] Initial release

- Support for `UPON` and `ON EXCEPTION` phrases of `DISPLAY` statements [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `ACCEPT` statements without screen handling, and for passing command-line arguments to interpreted programs [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `STRING` and `UNSTRING` statements [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `INSPECT` statements [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `INITIALIZE` statements [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Option `--iso-remainder`, for leaving `REMAINDER` targets unchanged on size errors of quotients, as ISO requires [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Option `--fatal-size-error`, for aborting on size errors in arithmetic statements that are not guarded by `ON SIZE ERROR` [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `MULTIPLY` and `DIVIDE` statements [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `COMPUTE` statements [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Fix addressing of table elements that are group items, and initialization of `FILLER` items [#???](https://github.com/OCamlPro/superbol-studio-oss/pull/???)
- Support for `EVALUATE` statements [#722](https://github.com/OCamlPro/superbol-studio-oss/pull/722)
- Option `--fatal-division-by-zero`, for aborting on divisions by zero that are not guarded by `ON SIZE ERROR` [#722](https://github.com/OCamlPro/superbol-studio-oss/pull/722)
- Support for relation, sign, class, and combined conditions, condition-names, and arithmetic expressions in conditions [#722](https://github.com/OCamlPro/superbol-studio-oss/pull/722)
- Support for structured `PROCEDURE DIVISION` [#722](https://github.com/OCamlPro/superbol-studio-oss/pull/722)
- Initial setup of the TramaBOL source code, with minimal support for running a "Hello World" program [#600](https://github.com/OCamlPro/superbol-studio-oss/pull/600)
