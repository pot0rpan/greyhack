import * as path from 'https://deno.land/std@0.83.0/path/mod.ts';

import reservedWords from './reserved.ts';

const readArgs = (): { srcPaths: string[]; flags: string[] } => {
  if (Deno.args.length < 1) {
    console.error('Invalid inputs');
    console.error('ghc [-c] src[ src ...]');
    console.error('Use -c option to keep comments');
    Deno.exit(1);
  }

  let srcPaths: string[] = [];
  const flags: string[] = [];

  // Parse both -a -b and -ab
  Deno.args.forEach((arg) => {
    if (arg.startsWith('-')) {
      for (const ch of Array.from(arg)) {
        if (ch === '-') continue;
        flags.push(ch);
      }
    } else {
      srcPaths.push(path.join(Deno.cwd(), arg));
    }
  });

  if (!srcPaths.length) {
    throw new Error('No source paths were provided');
  }

  return {
    srcPaths,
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
  if (pathParts.length < 1) throw new Error('Invalid path');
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
  flags: string[],
  handlers: LineHandlerFn[],
  skip: string[] = []
): Promise<string> => {
  let src = '';
  try {
    src = await getFileContent(srcPath);
  } catch (err) {
    console.error(err);
    console.error(`Could not read file ${srcPath}`);
    Deno.exit(1);
  }

  // Replace imports
  let lines: string[] = [];

  for (let line of src.split('\n')) {
    let isImport = false;

    if (line.trim().indexOf('//') === 0) {
      const importLine = line.trim().substr(2).trim();
      const parts = importLine.split(' ');
      if (parts.length === 2 && parts[0] === 'import') {
        try {
          const importPath = path.join(getParentPath(srcPath), parts[1]);
          if (!skip.includes(importPath)) {
            isImport = true;
            skip.push(importPath);

            // Recursively find files imported by imported files
            const importedParsed = await importDependecies(
              importPath,
              flags,
              handlers,
              skip
            );

            lines.push(...importedParsed.split('\n'));
          }
        } catch (err) {
          console.error(err);
          console.error('Could not resolve imports');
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

const compile = async (
  lineHandlers: LineHandlerFn[] = [],
  fullHandlers: FullHandlerFn[] = []
) => {
  const { srcPaths, flags } = readArgs();
  for (const srcPath of srcPaths) {
    let fullSrc = await importDependecies(srcPath, flags, lineHandlers);

    for (const handler of fullHandlers) {
      fullSrc = handler(fullSrc, flags);
    }

    if (fullSrc.length > 80000) {
      console.error('Built file will be over 80k character limit, aboring...');
      Deno.exit(1);
    }

    const destPath = path.join(
      getParentPath(srcPath),
      buildDistName(getFileName(srcPath))
    );

    try {
      await Deno.writeTextFile(destPath, fullSrc);
    } catch (err) {
      console.error(err);
      console.error('Could not write to output file');
      Deno.exit(1);
    }

    console.info('Built ' + destPath);
  }
};

type LineHandlerFn = (line: string, flags: string[]) => string | null;
type FullHandlerFn = (src: string, flags: string[]) => string;

// Extra handlers
const handleRemoveComments: LineHandlerFn = (line, flags) => {
  if (!flags.includes('c') && line.trim().startsWith('//')) {
    return null;
  }
  return line;
};

const handleShorthandOperators: LineHandlerFn = (line) => {
  const shorthands = [
    { operator: '+', pattern: new RegExp(/\S+\s?\+=/) },
    { operator: '-', pattern: new RegExp(/\S+\s?-=/) },
    { operator: '*', pattern: new RegExp(/\S+\s?\*=/) },
    { operator: '/', pattern: new RegExp(/\S+\s?\/=/) },
    { operator: '%', pattern: new RegExp(/\S+\s?%=/) },
  ];

  const incrementors = [
    { operator: '+', pattern: new RegExp(/\S+\+\+$/) },
    { operator: '-', pattern: new RegExp(/\S+--$/) },
  ];

  for (const op of shorthands) {
    if (op.pattern.test(line)) {
      const matches = op.pattern.exec(line);
      if (!matches) continue;

      for (const match of matches) {
        const varName = match.split(' ')[0];
        line = line.replaceAll(match, `${varName} = ${varName} ${op.operator}`);
      }
    }
  }

  for (const op of incrementors) {
    if (op.pattern.test(line)) {
      const matches = op.pattern.exec(line);
      if (!matches) continue;

      for (const match of matches) {
        const varName = match.substr(0, match.length - 2);
        line = line.replaceAll(
          match,
          `${varName} = ${varName} ${op.operator} 1`
        );
      }
    }
  }

  return line;
};

const handleMinify: FullHandlerFn = (src) => {
  const stringLiteralRegExp = new RegExp(/"([^"]|"")*"/gm);
  const wordRegExp = new RegExp(/\b\w+/g);

  const words = wordRegExp.exec(src) || [];
  const stringLiterals = stringLiteralRegExp.exec(src) || [];

  if (!words.length) {
    return src;
  }

  const wordsToMinify = words.filter((word) => {
    // Filter reserved words
    if (reservedWords.includes(word)) return false;

    // Filter words that appear in any string literals
    // stringLiterals may contain words that are also variable names
    // Ignore all of these until better RE is found
    for (let quoted of stringLiterals) {
      if (quoted.includes(word)) return false;
    }

    return true;
  });

  console.log({ words, stringLiterals, wordsToMinify });

  for (const word of wordsToMinify) {
    src = src.replace(word, 'min');
  }

  return src;
};

// Usage
// deno run --allow-read --allow-write ghc.ts [-c] src.ms

const lineExtensions: LineHandlerFn[] = [
  handleRemoveComments,
  handleShorthandOperators,
];

const fullExtensions: FullHandlerFn[] = [handleMinify];

compile(lineExtensions);
