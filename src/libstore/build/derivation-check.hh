#pragma once
///@file

#include "nix/store/derivations.hh"
#include "nix/store/derivation-options.hh"
#include "nix/store/path-info.hh"

namespace nix {

/**
 * If outputSpec is a CAFixed or CAFloating output, check that the actual output described in
 * info meets the requirements for a CA output.
 * Do nothing if outputSpec is not a CAFixed or CAFloating output.
 */
void checkCAOutput(
    const StoreDirConfig & store,
    const StorePath & drvPath,
    const DerivationOutput & outputSpec,
    const ValidPathInfo & info,
    const std::string & outputName);

struct AlreadyRegisteredOutput
{
    StorePath path;
};

/**
 * Final paths for all resolved outputs. Entries with ValidPathInfo are
 * being checked. Previously registered siblings participate in name
 * resolution and supply closure metadata through the store.
 */
using ResolvedBuildOutputs = std::map<std::string, std::variant<AlreadyRegisteredOutput, ValidPathInfo>>;

/**
 * Check that outputs meet the requirements specified by the
 * 'outputChecks' attribute (or the legacy
 * '{allowed,disallowed}{References,Requisites}' attributes).
 *
 * The outputs being checked may not be valid yet. References outside
 * that set must already be valid so their metadata is available.
 */
void checkOutputs(
    Store & store,
    const StorePath & drvPath,
    const BasicDerivation & drv,
    const decltype(DerivationOptions<StorePath>::outputChecks) & drvOptions,
    const ResolvedBuildOutputs & outputs);

} // namespace nix
