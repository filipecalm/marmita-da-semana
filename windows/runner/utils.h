#ifndef RUNNER_UTILS_H_
#define RUNNER_UTILS_H_

#include <string>
#include <vector>

// Creates a console for the process, and redirects stdout and stderr to
// it for both the runner and the Flutter engine.
void CreateAndAttachConsole();

// Returns the command line arguments, as a vector of strings.
std::vector<std::string> GetCommandLineArguments();

#endif  // RUNNER_UTILS_H_
