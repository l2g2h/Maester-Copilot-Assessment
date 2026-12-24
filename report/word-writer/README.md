# Word writer (copied, do not edit here)

The seven `.ps1` files in this folder turn text into the XML of a Word document and write the `.docx` file. They are an unchanged copy from the Maester fork at https://github.com/l2g2h/maester-secure-score , folder `powershell/internal/report/word`. `SOURCE.json` records the commit they were copied at and a SHA-256 hash of each file.

**Do not edit these files in this repository.** `tests/WordReport.ps1` compares each file with its recorded hash and fails when one differs.

To take a newer version:

1. Fix or change the function in the fork first.
2. Copy the changed files over the ones here, byte for byte.
3. Update `Commit`, `CopiedOn` and the hashes in `SOURCE.json`.
4. Run `./tests/WordReport.ps1`.

The layouts of the Copilot documents are not in this folder. They are in `report/CopilotWord.ps1`, which belongs to this repository.

## License of the copied files

MIT License

Copyright (c) 2024 Maester Team

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
