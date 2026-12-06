# iGPT

Interactive GPT CLI in Bash for OpenAI text completions models.

Query OpenAI's text completions API directly from your terminal — either via Docker (`linux/amd64` and `linux/arm64`) or by running the Bash script locally.

- **Source code:** [github.com/jhonesto/igpt](https://github.com/jhonesto/igpt)
- **Docker Hub:** [hub.docker.com/r/jhonesto/igpt](https://hub.docker.com/r/jhonesto/igpt)

## Supported Architectures

The Docker image `jhonesto/igpt:latest` is built as a multi-arch manifest supporting:

| Architecture | Platforms |
| --- | --- |
| `linux/amd64` | Intel / AMD (Linux, WSL, x86_64 servers) |
| `linux/arm64` | Apple Silicon (M-series Macs), ARM64 Linux, Raspberry Pi |

## Quick Start with Docker

To get started, you need an [OpenAI API Key](https://platform.openai.com/account/api-keys).

Pull and run interactively (Docker automatically selects the right architecture):

```bash
docker pull jhonesto/igpt:latest
docker run -it --rm jhonesto/igpt igpt
```

Or pass your API key via environment variable (`API_KEY` or `OPENAI_API_KEY`):

```bash
docker run -it --rm \
  -e API_KEY="YOUR-API-KEY-HERE" \
  jhonesto/igpt igpt
```

You can also customize the model, temperature, and max tokens at startup:

```bash
docker run -it --rm \
  -e API_KEY="YOUR-API-KEY-HERE" \
  -e MODEL="gpt-3.5-turbo-instruct" \
  -e TEMPERATURE="0.9" \
  -e MAX_TOKENS="1000" \
  jhonesto/igpt igpt
```

## Running Locally (Bash)

### Dependencies

- **bash** (4.0+): Bourne-Again SHell (on macOS, install a newer version via `brew install bash`)
- **curl**: To perform HTTP requests to the OpenAI API
- **python3**: To parse JSON responses

### Installation

Download `igpt.sh` from the [GitHub repository](https://github.com/jhonesto/igpt) and run it with:

```bash
bash igpt.sh
```

![figura 000](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt000.png)

Or make it executable and run it directly:

```bash
chmod +x igpt.sh
./igpt.sh
```

![figura 001](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt001.png)

### Usage

If `API_KEY` (and `OPENAI_API_KEY`) is empty, you will be prompted to enter your API key before sending prompts (input is hidden and displayed masked):

```bash
bash igpt.sh
```

![figura 002](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt002.png)

Or pass `API_KEY` inline (or export `OPENAI_API_KEY` in your shell):

```bash
API_KEY=YOUR-API-KEY-HERE bash igpt.sh
```

![figura 003](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt003.png)

Now you can type prompts directly in your terminal:

![figura 003a](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt003a.png)

You can also override any default parameter when starting the script:

```bash
API_KEY=YOUR-API-KEY-HERE MODEL=gpt-3.5-turbo-instruct TEMPERATURE=0.9 MAX_TOKENS=1000 bash igpt.sh
```

![figura 004](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt004.png)

## Configuration

### Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `API_KEY` | *(empty)* | OpenAI API Key. Falls back to `OPENAI_API_KEY` if unset. |
| `MODEL` | `gpt-3.5-turbo-instruct` | Model to use (`babbage-002`, `davinci-002`, `gpt-3.5-turbo-instruct`, `text-davinci-003`). |
| `TEMPERATURE` | `1.0` | Sampling temperature between `0` and `2`. |
| `MAX_TOKENS` | `1000` | Maximum number of tokens to generate (within the selected model's limit). |

### Customizing Colors

You can customize terminal colors by overriding `INPUT_COLOR`, `OUTPUT_COLOR`, `INFO_COLOR`, `ERROR_COLOR`, and `FORECOLOR` using ANSI color escape codes (e.g., `\033[36m`).

## Interactive Menu

While in the prompt, type `?` to open the interactive menu or `exit` to quit:

| Option | Description |
| --- | --- |
| `1) Interact to ChatGPT` | Return to the prompt. |
| `2) Set API Key` | Set or change your OpenAI API key (masked on display). |
| `3) Change Model` | Switch between available text completion models. |
| `4) Change Temperature` | Change response temperature (`0` to `2`). |
| `5) Change Max Tokens` | Change max tokens within the selected model's limit. |
| `6) Quit` | Exit the application. |

```text
What would you like to do? [1-6]
```

![figura 005](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt005.png)

Choose an option from the list and follow the instructions in the terminal:

![figura 006](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt006.png)

Make sure your [OpenAI API Key](https://platform.openai.com/account/api-keys) is valid:

![figura 007](https://raw.githubusercontent.com/jhonesto/files/main/images/iGPT/gpt007.png)

## Limitations & Platform Support

- This script uses OpenAI's text completions endpoint (`/v1/completions`).
- Runs natively on **Linux**, on **macOS** (with Bash 4+ via Homebrew or via the ARM64 Docker image), and on **Windows** (via WSL or Docker).

## Contributing & License

Issues and pull requests are welcome on the [GitHub repository](https://github.com/jhonesto/igpt).

Licensed under the [MIT License](./LICENSE).
