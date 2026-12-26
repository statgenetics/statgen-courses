# TWAS and fine-mapping

Both images include the notebooks and start JupyterLab like the [2026 MR exercise](../handouts_2026/Statistical_Genetics_Exercise_Instructions.pdf). To test local notebooks, run from the repository root.

```sh
docker build --build-context tutorials=../handson-tutorials/contents -f docker/twas.dockerfile -t statisticalgenetics/twas docker
docker run --rm -p 8888:8888 statisticalgenetics/twas
```

For fine-mapping, replace `twas` with `finemap`. Omit `--build-context tutorials=../handson-tutorials/contents` to build from `cumc/handson-tutorials` on `main`.

The other Dockerfiles date from 2020–2023 and are no longer maintained.
