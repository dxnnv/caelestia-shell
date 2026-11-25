pragma Singleton

import QtQuick
import Quickshell.Io

QtObject {
    id: root

    readonly property Component procComp: Component {
        Process {
            readonly property alias outText: out.text
            readonly property alias errText: err.text

            stdout: StdioCollector {
                id: out
            }
            stderr: StdioCollector {
                id: err
            }
        }
    }

    function run(args: var, workingDirectory = "", env: var): var {
        if (!args || !args.length)
            return Promise.resolve({
                code: -1,
                stdout: "",
                stderr: "Empty command"
            });

        return new Promise(resolve => {
            const proc = procComp.createObject(root, {
                command: args,
                workingDirectory,
                environment: env ?? {}
            });

            let started = false;

            function finish(code, stdout, stderr) {
                proc.destroy();
                resolve({
                    code,
                    stdout,
                    stderr
                });
            }

            proc.started.connect(() => {
                started = true;
            });
            proc.exited.connect(code => finish(code, proc.outText, proc.errText));
            proc.runningChanged.connect(() => {
                if (!proc.running && !started)
                    finish(-1, "", `Failed to start: ${args[0]}`);
            });
            proc.running = true;
        });
    }

    function must(args: var, workingDirectory = "", env: var): var {
        return run(args, workingDirectory, env).then(result => {
            if (result.code !== 0)
                throw new Error(`Process failed (${result.code}): ${result.stderr || result.stdout}`);
            return result.stdout;
        });
    }

    function sh(cmd: string, workingDirectory = "", env: var): var {
        return run(["bash", "-lc", cmd], workingDirectory, env);
    }

    function requireSh(cmd: string, workingDirectory = "", env: var): var {
        return must(["bash", "-lc", cmd], workingDirectory, env);
    }
}
