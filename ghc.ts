import * as path from 'https://deno.land/std@0.83.0/path/mod.ts';

const readArgs = (): { srcPath: string; flags: string[] } => {
  if (Deno.args.length < 1) {
    console.log('ghc [-c] <src_file>');
    Deno.exit(1);
  }

  let srcPath: string = null!;
  const flags: string[] = [];

  // Parse both -a -b and -ab
  Deno.args.forEach((arg) => {
    if (arg.startsWith('-')) {
      for (const ch of Array.from(arg)) {
        if (ch === '-') continue;
        flags.push(ch);
      }
    } else {
      srcPath = path.join(Deno.cwd(), arg);
    }
  });

  if (!srcPath) {
    throw new Error('No source path was provided');
  }

  return {
    srcPath,
    flags,
  };
};

const getFileContent = async (path: string): Promise<string> => {
  return await Deno.readTextFile(path);
};

const getParentPath = (path: string): string => {
  const pathParts = path.split('/');
  pathParts.pop();
  return pathParts.join('/');
};

const getFileName = (path: string): string => {
  const pathParts = path.split('/');
  if (pathParts.length < 2) throw new Error('Invalid path');
  return pathParts.pop() as string;
};

const buildDistName = (srcName: string): string => {
  const nameParts = srcName.split('.');
  return (
    nameParts.slice(0, nameParts.length - 1).join('.') +
    '.dist.' +
    nameParts.pop()
  );
};

const importDependecies = async (
  srcPath: string,
  flags: string[] = [],
  handlers: LineHandlerFn[] = []
): Promise<string> => {
  // Load and read in src file
  let src = '';
  try {
    src = await getFileContent(srcPath);
  } catch (err) {
    console.error(err);
    console.error('Could not read source file: ' + srcPath);
    Deno.exit(1);
  }

  // Replace imports and any other processing
  const lines = [];

  for (let line of src.split('\n')) {
    let isImport = false;

    if (line.trim().indexOf('//') === 0) {
      const importLine = line.trim().substr(2).trim();
      const parts = importLine.split(' ');
      if (parts.length === 2) {
        try {
          const importPath = path.join(getParentPath(srcPath), parts[1]);
          const importSrc = await getFileContent(importPath);
          if (importSrc !== null) {
            lines.push(...importSrc.split('\n'));
            isImport = true;
          }
        } catch (err) {
          console.error(err);
          Deno.exit(1);
        }
      }
    }

    if (!isImport) {
      lines.push(line);
    }
  }

  // Run all other line handlers
  const _lines = [];
  for (let _line of lines) {
    let line: string | null = _line;
    for (const handlerFn of handlers) {
      line = handlerFn(line, flags);
      if (line === null) break;
    }
    if (line != null) _lines.push(line);
  }

  // Remove excessive newlines, add one at the end
  return _lines.join('\n').replace(/\n\n+/g, '\n\n').trim() + '\n';
};

const compile = async (handlers: LineHandlerFn[] = []) => {
  const { srcPath, flags } = readArgs();

  const fullSrc = await importDependecies(srcPath, flags, handlers);

  const destPath = path.join(
    getParentPath(srcPath),
    buildDistName(getFileName(srcPath))
  );

  try {
    await Deno.writeTextFile(destPath, fullSrc);
  } catch (err) {
    console.error(err);
    Deno.exit(1);
  }

  console.log('Built ' + destPath);
};

type LineHandlerFn = (line: string, flags: string[]) => string | null;

// Extra handlers
const handleRemoveComments: LineHandlerFn = (line, flags) => {
  if (flags.includes('c') && line.trim().startsWith('//')) {
    return null;
  }
  return line;
};

compile([handleRemoveComments]);

// Usage: deno run --allow-read --allow-write ghc.ts [-c] src.ms
