/**
 * Route tests sign tokens for made-up athletes ("athlete-1", "coach") without
 * creating their accounts. requireAuth now asks whether the account still
 * exists (`select: { createdAt }`); this answers that one question with "since
 * 1970" for anyone the fake doesn't know, and leaves every other lookup alone.
 * The real check is tested in requireAuth.test.js and athlete.test.js.
 */
export function signedUp(prisma) {
  const athlete = prisma.athlete ?? {};
  const original = athlete.findUnique?.bind(athlete);
  prisma.athlete = {
    ...athlete,
    async findUnique(args) {
      const found = original ? await original(args) : null;
      if (!found && args?.select?.createdAt && Object.keys(args.select).length === 1) {
        return { createdAt: new Date(0) };
      }
      return found;
    },
  };
  return prisma;
}
